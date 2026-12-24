// メンバータイルの長押しで、オーナーだけがメンバーを削除できることを確認する。

import 'package:firebase_auth_mocks/firebase_auth_mocks.dart' as auth_mocks;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goshopping/l10n/l10n.dart';
import 'package:goshopping/models/shared_group.dart';
import 'package:goshopping/providers/auth_provider.dart';
import 'package:goshopping/providers/shared_group_provider.dart';
import 'package:goshopping/services/group_member_removal_service.dart';
import 'package:goshopping/widgets/member_tile_with_whiteboard.dart';

const _owner = SharedGroupMember(
    memberId: 'owner', name: 'O', contact: '', role: SharedGroupRole.owner);
const _member = SharedGroupMember(
    memberId: 'm1', name: 'A', contact: '', role: SharedGroupRole.member);

class _FakeGroups extends AllGroupsNotifier {
  @override
  Future<List<SharedGroup>> build() async => const [
        SharedGroup(
          groupId: 'g1',
          groupName: '家族',
          ownerUid: 'owner',
          allowedUid: ['owner', 'm1'],
          members: [_owner, _member],
        ),
      ];
}

class _FakeRemoval extends Fake implements GroupMemberRemovalService {
  final removed = <String>[];
  bool fails = false;

  @override
  Future<void> removeMember({
    required String groupId,
    required String memberUid,
  }) async {
    if (fails) throw StateError('failed');
    removed.add('$groupId/$memberUid');
  }
}

void main() {
  late _FakeRemoval removal;

  Future<void> pumpTile(WidgetTester tester,
      {required String signedInUid, SharedGroupMember member = _member}) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        authStateProvider.overrideWith(
            (ref) => Stream.value(auth_mocks.MockUser(uid: signedInUid))),
        allGroupsProvider.overrideWith(_FakeGroups.new),
        groupMemberRemovalServiceProvider.overrideWithValue(removal),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: MemberTileWithWhiteboard(member: member, groupId: 'g1'),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  setUp(() => removal = _FakeRemoval());

  testWidgets('オーナーが長押しして確認すると削除する', (tester) async {
    await pumpTile(tester, signedInUid: 'owner');
    await tester.longPress(find.byType(ListTile));
    await tester.pumpAndSettle();

    expect(find.text(texts.removeMember), findsOneWidget);
    expect(removal.removed, isEmpty);

    await tester.tap(find.text(texts.delete));
    await tester.pumpAndSettle();
    expect(removal.removed, ['g1/m1']);
    expect(find.text(texts.memberRemoved('A')), findsOneWidget);
  });

  testWidgets('キャンセルすると削除しない', (tester) async {
    await pumpTile(tester, signedInUid: 'owner');
    await tester.longPress(find.byType(ListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text(texts.cancel));
    await tester.pumpAndSettle();
    expect(removal.removed, isEmpty);
  });

  testWidgets('失敗したらエラーを表示する', (tester) async {
    removal.fails = true;
    await pumpTile(tester, signedInUid: 'owner');
    await tester.longPress(find.byType(ListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text(texts.delete));
    await tester.pumpAndSettle();
    expect(find.text(texts.removeMemberFailed), findsOneWidget);
  });

  testWidgets('オーナー以外は長押ししても確認画面が出ない', (tester) async {
    await pumpTile(tester, signedInUid: 'm1');
    await tester.longPress(find.byType(ListTile));
    await tester.pumpAndSettle();
    expect(find.text(texts.removeMember), findsNothing);
  });

  testWidgets('オーナー自身のタイルは削除できない', (tester) async {
    await pumpTile(tester, signedInUid: 'owner', member: _owner);
    await tester.longPress(find.byType(ListTile));
    await tester.pumpAndSettle();
    expect(find.text(texts.removeMember), findsNothing);
  });
}
