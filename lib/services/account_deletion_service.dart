import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_logger.dart';

/// アカウント削除時に、ユーザーに紐づくデータを削除するサービス
///
/// 再認証と Firebase Auth アカウント自体の削除は呼び出し側が行う。
class AccountDeletionService {
  AccountDeletionService({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  /// 1回のバッチで削除する件数（Firestore の上限 500 件に余裕を持たせる）
  static const int _batchSize = 400;

  /// オーナーのグループ直下にあるサブコレクション（whiteboards は配下も消すため別処理）
  static const List<String> _groupSubCollections = [
    'sharedLists',
    'keyExchangeEvents',
    'keyRecoveryEnvelopes',
    'invitations',
  ];

  /// ユーザー固有の値を保存している SharedPreferences のキー
  ///
  /// 表示言語やアプリモードなど、端末の設定は残す。
  static const Set<String> _userPreferenceKeys = {
    'user_name',
    'user_email',
    'user_id',
    'saved_email_for_signin',
    'saved_email_address',
    'last_used_uid',
    'selected_group_id',
    'current_list_id',
    'group_list_map',
    'last_used_group_id',
    'last_used_shared_list_id',
    'last_used_shopping_list_id',
    'purchase_type_cache',
    'purchase_type_cache_timestamp',
    'pending_invitation',
    'error_logs',
  };

  /// グループ鍵と個人用ホワイトボードのキャッシュのキー接頭辞
  static const List<String> _userPreferencePrefixes = [
    'group_key_v1:',
    'group_key_version_v1:',
    'group_key_reencrypting_v1:',
    'group_key_previous_v1:',
    'personal_whiteboard_cache:',
    'personal_whiteboard_pending_stroke_ids:',
    'personal_whiteboard_strokes_version:',
  ];

  /// Firestore 上のユーザーのデータを削除する
  ///
  /// サブコレクションの権限判定は親グループを参照するため、必ず
  /// 「サブコレクション → 親グループ → ユーザープロファイル」の順に削除する。
  Future<void> deleteFirestoreData(String uid) async {
    final groups = _firestore.collection('SharedGroups');

    final ownedGroups = await groups.where('ownerUid', isEqualTo: uid).get();
    for (final group in ownedGroups.docs) {
      await _deleteOwnedGroup(group.reference);
    }
    Log.info('✅ [DELETE_ACCOUNT] オーナーのグループ削除: ${ownedGroups.docs.length}件');

    final joinedGroups =
        await groups.where('allowedUid', arrayContains: uid).get();
    for (final group in joinedGroups.docs) {
      if (group.data()['ownerUid'] == uid) continue;
      await _leaveGroup(group, uid);
    }
    Log.info('✅ [DELETE_ACCOUNT] 参加グループからの退出完了');

    final notifications = await _firestore
        .collection('notifications')
        .where('userId', isEqualTo: uid)
        .get();
    await _deleteAll(notifications.docs.map((doc) => doc.reference));

    final userDoc = _firestore.collection('users').doc(uid);
    final accepted = await userDoc.collection('acceptedInvitations').get();
    await _deleteAll([
      ...accepted.docs.map((doc) => doc.reference),
      userDoc,
    ]);
    Log.info('✅ [DELETE_ACCOUNT] 通知・ユーザープロファイル削除完了');
  }

  Future<void> _deleteOwnedGroup(
      DocumentReference<Map<String, dynamic>> group) async {
    final whiteboards = await group.collection('whiteboards').get();
    for (final whiteboard in whiteboards.docs) {
      await _deleteWhiteboard(whiteboard.reference);
    }
    for (final name in _groupSubCollections) {
      final snapshot = await group.collection(name).get();
      await _deleteAll(snapshot.docs.map((doc) => doc.reference));
    }
    await group.delete();
  }

  /// 他の人のグループから、自分のホワイトボードとメンバー情報を取り除く
  Future<void> _leaveGroup(
    QueryDocumentSnapshot<Map<String, dynamic>> group,
    String uid,
  ) async {
    // 退出後は読めなくなるため、ホワイトボードを先に削除する
    final whiteboards = await group.reference
        .collection('whiteboards')
        .where('ownerId', isEqualTo: uid)
        .get();
    for (final whiteboard in whiteboards.docs) {
      await _deleteWhiteboard(whiteboard.reference);
    }

    final ownEntries = findMemberEntries(group.data()['members'], uid);
    await group.reference.update({
      'allowedUid': FieldValue.arrayRemove([uid]),
      if (ownEntries.isNotEmpty) 'members': FieldValue.arrayRemove(ownEntries),
    });
  }

  Future<void> _deleteWhiteboard(
      DocumentReference<Map<String, dynamic>> whiteboard) async {
    final strokes = await whiteboard.collection('strokes').get();
    await _deleteAll(strokes.docs.map((doc) => doc.reference));
    await whiteboard.delete();
  }

  Future<void> _deleteAll(Iterable<DocumentReference<Object?>> refs) async {
    final targets = refs.toList();
    for (var start = 0; start < targets.length; start += _batchSize) {
      final batch = _firestore.batch();
      targets.skip(start).take(_batchSize).forEach(batch.delete);
      await batch.commit();
    }
  }

  /// `members` 配列から [uid] の要素を、保存されている形のまま取り出す
  ///
  /// `FieldValue.arrayRemove` は要素が完全に一致しないと削除しないため、
  /// `memberId` だけのマップを渡してはならない。
  static List<Map<String, dynamic>> findMemberEntries(
      Object? members, String uid) {
    if (members is! List) return const [];
    return members
        .whereType<Map>()
        .where((member) => member['memberId'] == uid)
        .map((member) => Map<String, dynamic>.from(member))
        .toList();
  }

  /// SharedPreferences に残るユーザー固有の値を削除する
  static Future<void> clearUserPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final targets = prefs.getKeys().where((key) =>
        _userPreferenceKeys.contains(key) ||
        _userPreferencePrefixes.any(key.startsWith));
    for (final key in targets.toList()) {
      await prefs.remove(key);
    }
    Log.info('✅ [DELETE_ACCOUNT] SharedPreferences のユーザー情報を削除');
  }
}
