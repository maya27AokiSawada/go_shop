// GroupMemberRemovalService のテスト。
//
// - オーナーだけがメンバーを削除でき、鍵のローテーションと通知まで行う
// - オーナー以外・オーナー自身の削除・サーバーに届かない場合は、何も書き込まない

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart' as auth_mocks;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goshopping/datastore/hive_shared_group_repository.dart';
import 'package:goshopping/datastore/shared_group_repository.dart';
import 'package:goshopping/models/shared_group.dart';
import 'package:goshopping/providers/firestore_provider.dart';
import 'package:goshopping/services/group_key_rotation_service.dart';
import 'package:goshopping/services/group_member_removal_service.dart';
import 'package:goshopping/services/notification_service.dart';
import 'package:mockito/mockito.dart';

import 'invitation_key_exchange_test.mocks.dart';

const _group = SharedGroup(
  groupId: 'g1',
  groupName: '家族',
  ownerUid: 'owner',
  allowedUid: ['owner', 'm1', 'm2'],
  members: [
    SharedGroupMember(
        memberId: 'owner', name: 'O', contact: '', role: SharedGroupRole.owner),
    SharedGroupMember(
        memberId: 'm1', name: 'A', contact: '', role: SharedGroupRole.member),
    SharedGroupMember(
        memberId: 'm2', name: 'B', contact: '', role: SharedGroupRole.manager),
  ],
);

class _FakeRepository extends Fake implements SharedGroupRepository {
  SharedGroup? written;

  @override
  Future<SharedGroup> getGroupById(String groupId) async => _group;

  @override
  Future<SharedGroup> updateGroup(String groupId, SharedGroup group) async =>
      written = group;
}

class _FakeHiveRepository extends Fake implements HiveSharedGroupRepository {
  SharedGroup? written;

  @override
  Future<SharedGroup> updateGroup(String groupId, SharedGroup group) async =>
      written = group;
}

class _FakeRotation extends Fake implements GroupKeyRotationService {
  Set<String> removed = {};

  @override
  Future<void> rotateIfMembersDeparted({
    required String groupId,
    Set<String> removedUids = const {},
    bool force = false,
  }) async =>
      removed = removedUids;
}

class _FakeNotifications extends Fake implements NotificationService {
  final sent = <(String, NotificationType)>[];

  @override
  Future<void> sendNotification({
    required String targetUserId,
    required NotificationType type,
    required String groupId,
    required String message,
    Map<String, dynamic>? metadata,
  }) async =>
      sent.add((targetUserId, type));

  @override
  Future<void> sendNotificationToGroup({
    required String groupId,
    required NotificationType type,
    required String message,
    List<String>? excludeUserIds,
    Map<String, dynamic>? metadata,
  }) async =>
      sent.add(('group:$groupId', type));
}

void main() {
  late _FakeRepository repository;
  late _FakeHiveRepository hive;
  late _FakeRotation rotation;
  late _FakeNotifications notifications;

  Future<void> remove(String memberUid,
      {String signedInUid = 'owner', bool offline = false}) async {
    final firestore = MockFirebaseFirestore();
    final groups = MockCollectionReference<Map<String, dynamic>>();
    final doc = MockDocumentReference<Map<String, dynamic>>();
    when(firestore.collection('SharedGroups')).thenReturn(groups);
    when(groups.doc('g1')).thenReturn(doc);
    when(doc.get(any)).thenAnswer((_) async {
      if (offline) {
        throw FirebaseException(plugin: 'firestore', code: 'unavailable');
      }
      return MockDocumentSnapshot<Map<String, dynamic>>();
    });

    final service = Provider((ref) => GroupMemberRemovalService(
          ref,
          auth: auth_mocks.MockFirebaseAuth(
            signedIn: true,
            mockUser: auth_mocks.MockUser(uid: signedInUid),
          ),
          firestoreRepository: repository,
        ));
    final container = ProviderContainer(overrides: [
      firestoreProvider.overrideWithValue(firestore),
      hiveSharedGroupRepositoryProvider.overrideWithValue(hive),
      groupKeyRotationServiceProvider.overrideWithValue(rotation),
      notificationServiceProvider.overrideWithValue(notifications),
    ]);
    addTearDown(container.dispose);

    await container
        .read(service)
        .removeMember(groupId: 'g1', memberUid: memberUid);
    await pumpEventQueue();
  }

  setUp(() {
    repository = _FakeRepository();
    hive = _FakeHiveRepository();
    rotation = _FakeRotation();
    notifications = _FakeNotifications();
  });

  test('オーナーが削除すると、アクセス権・ローカル・鍵・通知に反映する', () async {
    await remove('m1');

    expect(repository.written!.allowedUid, ['owner', 'm2']);
    expect(
        repository.written!.members!.map((m) => m.memberId), ['owner', 'm2']);
    expect(hive.written, repository.written);
    expect(rotation.removed, {'m1'});
    expect(notifications.sent, [
      ('m1', NotificationType.groupLeft),
      ('group:g1', NotificationType.groupUpdated),
    ]);
  });

  test('オーナー以外は、管理者でも削除できない', () async {
    await expectLater(remove('m1', signedInUid: 'm2'), throwsStateError);
    expect(repository.written, isNull);
  });

  test('オーナー自身は削除できない', () async {
    await expectLater(remove('owner'), throwsStateError);
    expect(repository.written, isNull);
  });

  test('サーバーに届かなければ何も変更しない', () async {
    await expectLater(
        remove('m1', offline: true), throwsA(isA<FirebaseException>()));
    expect(repository.written, isNull);
    expect(hive.written, isNull);
    expect(notifications.sent, isEmpty);
  });

  test('すでにいないメンバーなら何も書き込まずに終わる', () async {
    await remove('gone');
    expect(repository.written, isNull);
    expect(notifications.sent, isEmpty);
  });
}
