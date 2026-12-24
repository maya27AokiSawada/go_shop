import 'package:flutter_test/flutter_test.dart';
import 'package:goshopping/services/account_deletion_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('findMemberEntries', () {
    test('自分の要素だけを、全フィールドを保ったまま返す', () {
      final own = {'memberId': 'me', 'name': 'enc:a', 'contact': 'enc:b'};
      final entries = AccountDeletionService.findMemberEntries([
        own,
        {'memberId': 'other', 'name': 'enc:c'},
      ], 'me');
      expect(entries, [own]);
    });

    test('members がない場合や該当者がいない場合は空', () {
      expect(AccountDeletionService.findMemberEntries(null, 'me'), isEmpty);
      expect(
        AccountDeletionService.findMemberEntries([
          {'memberId': 'other'}
        ], 'me'),
        isEmpty,
      );
    });
  });

  test('ユーザー固有の値だけを消し、端末の設定は残す', () async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'name',
      'saved_email_for_signin': 'a@example.com',
      'group_key_v1:g1': 'key',
      'personal_whiteboard_cache:me:g1:me': '{}',
      'language_code': 'pt',
      'data_version': 3,
    });
    await AccountDeletionService.clearUserPreferences();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {'language_code', 'data_version'});
  });
}
