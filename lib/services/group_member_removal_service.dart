import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datastore/firestore_shared_group_repository.dart';
import '../datastore/hive_shared_group_repository.dart';
import '../datastore/shared_group_repository.dart';
import '../providers/firestore_provider.dart';
import '../providers/shared_group_provider.dart';
import '../utils/app_logger.dart';
import 'group_key_rotation_service.dart';
import 'notification_service.dart';

final groupMemberRemovalServiceProvider = Provider<GroupMemberRemovalService>(
    (ref) => GroupMemberRemovalService(ref));

/// オーナーがグループからほかのメンバーを削除する。
///
/// Firestore への反映を確認してから完了とする。反映前に完了を伝えると、
/// 削除したはずのメンバーがデータを読める状態に気づけないため、
/// オフラインでは失敗させる。
class GroupMemberRemovalService {
  GroupMemberRemovalService(
    this._ref, {
    FirebaseAuth? auth,
    SharedGroupRepository? firestoreRepository,
  })  : _injectedAuth = auth,
        _injectedRepository = firestoreRepository;

  final Ref _ref;
  final FirebaseAuth? _injectedAuth;
  final SharedGroupRepository? _injectedRepository;

  static const Duration _serverCheckTimeout = Duration(seconds: 10);

  Future<void> removeMember({
    required String groupId,
    required String memberUid,
  }) async {
    final firestore = _ref.read(firestoreProvider);

    // サーバーに届くことを確認する（オフラインなら例外になる）
    await firestore
        .collection('SharedGroups')
        .doc(groupId)
        .get(const GetOptions(source: Source.server))
        .timeout(_serverCheckTimeout);

    final repository =
        _injectedRepository ?? FirestoreSharedGroupRepository(firestore);
    final group = await repository.getGroupById(groupId);

    final currentUid =
        (_injectedAuth ?? FirebaseAuth.instance).currentUser?.uid;
    if (currentUid == null || group.ownerUid != currentUid) {
      throw StateError('メンバーを削除できるのはグループのオーナーのみです');
    }
    if (memberUid == group.ownerUid) {
      throw StateError('オーナーは削除できません');
    }

    final member =
        group.members?.where((m) => m.memberId == memberUid).firstOrNull;
    if (member == null) {
      // ほかの端末で削除済み、または本人が退出済み
      Log.info('ℹ️ [MEMBER_REMOVAL] すでにグループにいません');
      _ref.invalidate(allGroupsProvider);
      return;
    }

    final updatedGroup = group.removeMember(member);
    await repository.updateGroup(groupId, updatedGroup);
    Log.info(
        '✅ [MEMBER_REMOVAL] メンバーを削除: ${AppLogger.maskGroupId(groupId)}, ${AppLogger.maskUserId(memberUid)}');

    // ここから先の失敗は、削除そのものの失敗として扱わない
    try {
      await _ref
          .read(hiveSharedGroupRepositoryProvider)
          .updateGroup(groupId, updatedGroup);
    } catch (e) {
      Log.warning('⚠️ [MEMBER_REMOVAL] ローカルの更新に失敗: $e');
    }
    _ref.invalidate(selectedGroupNotifierProvider);
    _ref.invalidate(allGroupsProvider);

    // 削除したメンバーが以後のデータを旧鍵で読めないよう、鍵をローテーションする
    unawaited(
        _ref.read(groupKeyRotationServiceProvider).rotateIfMembersDeparted(
              groupId: groupId,
              removedUids: {memberUid},
              force: true,
            ));

    unawaited(_notify(
      groupId: groupId,
      groupName: updatedGroup.groupName,
      memberUid: memberUid,
      memberName: member.name,
    ));
  }

  Future<void> _notify({
    required String groupId,
    required String groupName,
    required String memberUid,
    required String memberName,
  }) async {
    try {
      final notifications = _ref.read(notificationServiceProvider);
      // 受け取った端末は groupLeft の処理でグループを画面から消す
      await notifications.sendNotification(
        targetUserId: memberUid,
        type: NotificationType.groupLeft,
        groupId: groupId,
        message: '「$groupName」のメンバーから削除されました',
        metadata: {'groupName': groupName, 'removedByOwner': true},
      );
      await notifications.sendNotificationToGroup(
        groupId: groupId,
        type: NotificationType.groupUpdated,
        message: '$memberName が「$groupName」のメンバーから削除されました',
        metadata: {
          'groupName': groupName,
          'removedUserUid': memberUid,
          'removedUserName': memberName,
        },
      );
    } catch (e) {
      Log.warning('⚠️ [MEMBER_REMOVAL] 通知の送信に失敗: $e');
    }
  }
}
