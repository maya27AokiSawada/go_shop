import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goshopping/datastore/hive_shared_list_repository.dart';
import 'package:goshopping/datastore/hybrid_shared_list_repository.dart';
import 'package:goshopping/flavors.dart';
import 'package:goshopping/models/shared_list.dart';
import 'package:hive/hive.dart';

const _listId = 'list-1';
const _groupId = 'group-1';

SharedList _list(List<String> itemNames, {String listId = _listId}) =>
    SharedList(
      ownerUid: 'owner',
      groupId: _groupId,
      groupName: 'group',
      listId: listId,
      listName: 'list',
      createdAt: DateTime(2026, 1, 1),
      items: {
        for (final name in itemNames)
          name: SharedItem(
            memberId: 'owner',
            name: name,
            registeredDate: DateTime(2026, 1, 1),
            itemId: name,
          ),
      },
    );

List<String> _names(SharedList? list) => list!.items.keys.toList();

void main() {
  late Directory tempDir;
  late Box<SharedList> box;
  late ProviderContainer container;
  late HiveSharedListRepository repository;

  setUpAll(() {
    if (!Hive.isAdapterRegistered(SharedListAdapter().typeId)) {
      Hive.registerAdapter(SharedListAdapter());
    }
    if (!Hive.isAdapterRegistered(SharedItemAdapter().typeId)) {
      Hive.registerAdapter(SharedItemAdapter());
    }
    if (!Hive.isAdapterRegistered(ListTypeAdapter().typeId)) {
      Hive.registerAdapter(ListTypeAdapter());
    }
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_watch_test');
    Hive.init(tempDir.path);
    box = await Hive.openBox<SharedList>('sharedLists');
    container = ProviderContainer();
    repository = container.read(hiveSharedListRepositoryProvider);
  });

  tearDown(() async {
    container.dispose();
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  test('購読開始時に現在の内容を流し、保存されたら待たずに流す', () async {
    await box.put(_listId, _list(['milk']));
    final events = <SharedList?>[];
    final sub =
        repository.watchSharedList(_groupId, _listId).listen(events.add);
    await settle();
    expect(events.map(_names), [
      ['milk']
    ]);

    await repository.updateSharedList(_list(['milk', 'gym']));
    await settle();
    expect(_names(events.last), ['milk', 'gym']);
    await sub.cancel();
  });

  test('別のリストの保存では流さない', () async {
    await box.put(_listId, _list(['milk']));
    final events = <SharedList?>[];
    final sub =
        repository.watchSharedList(_groupId, _listId).listen(events.add);
    await settle();
    await repository.updateSharedList(_list(['x'], listId: 'other'));
    await settle();
    expect(events, hasLength(1));
    await sub.cancel();
  });

  test('Boxが一時的に空になっても即座に null を流さず、入れ直した内容を流す', () async {
    await box.put(_listId, _list(['milk']));
    final events = <SharedList?>[];
    final sub =
        repository.watchSharedList(_groupId, _listId).listen(events.add);
    await settle();
    await box.clear();
    await settle();
    expect(events, isNot(contains(null)));

    await repository.updateSharedList(_list(['eggs']));
    await settle();
    expect(_names(events.last), ['eggs']);
    await sub.cancel();
  });

  test('購読をやめた後の保存でエラーにならない', () async {
    final events = <SharedList?>[];
    final sub =
        repository.watchSharedList(_groupId, _listId).listen(events.add);
    await sub.cancel();
    await repository.updateSharedList(_list(['milk']));
    await settle();
    expect(events, isEmpty);
  });

  testWidgets('削除されたリストは30秒ごとの読み直しで null になる', (tester) async {
    // Box に無いリスト = 削除済み。購読開始時には流さない。
    final events = <SharedList?>[];
    final sub =
        repository.watchSharedList(_groupId, _listId).listen(events.add);
    await tester.pump(const Duration(seconds: 1));
    expect(events, isEmpty);
    await tester.pump(const Duration(seconds: 30));
    expect(events, [null]);
    // 擬似時間の中では await すると完了しないため待たない
    unawaited(sub.cancel());
    await tester.pump();
  });

  test('dev版のHybridリポジトリでも保存が待たずに届く', () async {
    F.appFlavor = Flavor.dev;
    await box.put(_listId, _list([]));
    final hybridProvider = Provider((ref) => HybridSharedListRepository(ref));
    final hybrid = container.read(hybridProvider);
    final events = <SharedList?>[];
    final sub = hybrid.watchSharedList(_groupId, _listId).listen(events.add);
    await settle();
    await repository.updateSharedList(_list(['gym']));
    await settle();
    expect(_names(events.last), ['gym']);
    await sub.cancel();
  });
}
