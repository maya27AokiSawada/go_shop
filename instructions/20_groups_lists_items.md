# グループ・リスト・アイテム管理指示書

> 共通ルールは `00_project_common.md` を先に読むこと。

---

## 1. 基本方針

- **CRUD はすべて Firestore 優先**
- Hive はキャッシュ用途のみ（write-through で更新する）
- **差分同期**（Map フィールド単位の更新）を必須とする
- Hybrid リポジトリで Firestore 失敗後も Hive 書き込みを必ず続行する

```dart
// ✅ 正しい — Firestore 失敗でも Hive は続行
try {
  await _firestoreRepo!.createGroup(...);
} catch (_) {}
await _hiveRepo.createGroup(...);
```

---

## 1.1 Free / Premium プランのグループ制限

| プラン | グループ数 | 1グループのメンバー数 |
| ------ | ---------- | ---------------------- |
| Free | 最大3個 | 最大10人 |
| Premium | 最大20個 | 最大50人 |

- 上限値は `SubscriptionLimits` で一元管理する。
- グループ作成時は `AllGroupsNotifier.createNewGroup()` でプラン上限を確認し、Freeプランの4個目またはPremiumプランの21個目を拒否する。
- メンバー追加時は、管理画面の直接リポジトリ呼び出しと `SelectedGroupNotifier.addMember()` の両方でプラン上限を確認する。片方だけの検証では別経路から制限を回避できる。
- PremiumからFreeへ切り替える前に、グループ数が3個以下であり、すべてのグループのメンバー数が10人以下であることを確認する。
- 家族特典の解除・解約などでグループ数が上限を超えた場合（`groupLimitStatusProvider.isExceeded`）は、リスト画面（下部ナビ index 2）を開けなくし、ホーム画面とグループ画面に `GroupLimitWarningBanner` を表示して削除・退出を促す。グループ一覧の読み込み中は超過扱いにしない。

## 2. ID 生成

- グループ ID: `DeviceIdPrefix_timestamp`（例: `a3f8c9d2_1707835200000`）
- リスト ID: `DeviceIdPrefix_uuid8`（例: `a3f8c9d2_f3e1a7b4`）
- `DeviceIdService.generateGroupId()` / `generateListId()` を使う
- `timestamp.toString()` のみの実装は衝突リスクがあり **禁止**

---

## 3. SharedItem 差分同期（必須）

SharedItem は `Map<String, SharedItem>` 形式。**全件置換禁止**。

```dart
// ❌ 禁止 — リスト全体を送信（~5KB）
final updated = currentList.copyWith(items: {...currentList.items, newItem.itemId: newItem});
await repository.updateSharedList(updated);

// ✅ 正しい — 単一アイテムのみ送信（~500B）
await repository.addSingleItem(currentList.listId, newItem);
await repository.updateSingleItem(currentList.listId, updatedItem);
await repository.removeSingleItem(currentList.listId, itemId);  // 論理削除
```

Firestore 側は `items.{itemId}` フィールド単位で更新する:

```dart
await docRef.update({
  'items.${item.itemId}': _itemToFirestore(item),
  'updatedAt': FieldValue.serverTimestamp(),
});
```

### UI 表示では必ず `activeItems` ゲッターを使う

```dart
// ❌ 禁止 — 論理削除済みアイテムも表示される
for (var item in currentList.items.values) { ... }

// ✅ 正しい
for (var item in currentList.activeItems) { ... }
```

---

## 4. DropdownButton の重複値禁止

`DropdownButton` に同じ値が複数存在すると Flutter assertion error になる。
**Provider 層と UI 層の両方で groupId 重複除去を行う**。

```dart
// ✅ Provider 層: allGroupsProvider で重複除去
final uniqueGroups = <String, SharedGroup>{};
for (final group in filteredGroups) {
  uniqueGroups[group.groupId] = group;
}
return uniqueGroups.values.toList();

// ✅ UI 層: Dropdown items でも重複除去
items: existingGroups
    .fold<Map<String, SharedGroup>>({}, (map, g) {
      map[g.groupId] = g;
      return map;
    })
    .values
    .map((g) => DropdownMenuItem(value: g, child: Text(g.groupName)))
    .toList()
```

---

## 5. グループ削除・メンバー離脱

- **グループ削除**（オーナーのみ）
  - Firestore から削除
  - 全メンバーに `groupDeleted` 通知を送信
  - 受信側は Hive からも削除して UI を更新

- **グループ離脱**（メンバーのみ）
  - オーナーへ離脱通知を送る処理を非ブロッキング（ノンブロッキング）で実行する。
  - 自分自身のメンバー情報をプールから除外し、`removeMember` 等を呼び出して非同期的に Firestore と Hive から自分を削除する。
  - **重要（UX改善/他者オーナーオフライン対策）**: ネットワーク切断や他オーナーのオフライン状態に影響されることなく即座に離脱を完了させるため、ローカルの Hive から当該グループと紐づくすべての買い物リスト（SharedList）を即座に削除（論理・物理削除）し、さらに `allGroupsProvider` を `ref.invalidate` して UI を即座にリアクティブ更新・反映する。
  - オーナーは離脱不可（削除のみ）

- **メンバー削除**（オーナーのみ・メンバー管理画面でメンバータイルを長押し）
  - `GroupMemberRemovalService.removeMember()` で行う。UI の表示条件だけでなく、サービス側でも `ownerUid` を確認する。
  - Firestore への反映を確認してから完了とする。サーバーに届かなければ失敗させ、何も変更しない。
  - `SharedGroupRepository.removeMember()` は使わない（Firestore への反映を待たず、失敗してもログに出すだけで、dev では書き込まない）。
  - 反映後に鍵をローテーションし、本人へ `groupLeft`（`metadata.removedByOwner: true`）、残りのメンバーへ `groupUpdated`（`metadata.removedUserName`）を送る。

---

## 5.1 リスト削除権限

- **削除可能なユーザー**: グループオーナー（`group.ownerUid == currentUid`）または リスト作成者（`list.ownerUid == currentUid`）
- **削除ボタンは権限あり時のみ表示する**（UI で非表示 + `_showDeleteListDialog` 内でも二重チェック）

```dart
// ✅ build() で canDelete を計算
final canDelete = currentUid != null &&
    (currentUid == currentGroup?.ownerUid ||
        currentUid == currentList.ownerUid);

// ✅ ボタン表示制御
if (currentList != null && canDelete)
  IconButton(icon: Icon(Icons.delete_outline), ...)
```

---

## 6. Hive クリーンアップ

`allowedUid` に現在ユーザーが含まれないグループは Hive から削除する。
**Firestore は削除しない**（他ユーザーが使用している可能性があるため）。

```dart
for (final group in await hiveRepository.getAllGroups()) {
  if (!group.allowedUid.contains(currentUserId)) {
    await hiveRepository.deleteGroup(group.groupId);  // Hive のみ
  }
}
```

---

## 7. メンバーロール管理

### `_parseRole()` は `SharedGroupRole` の全値を網羅すること

Firestore アダプター（`firestore_shared_group_adapter.dart`）の `_parseRole()` は
`SharedGroupRole` の **全 enum 値** と 1 対 1 で対応させる。
新ロールを追加したとき **必ず両方を更新する**。

```dart
// ✅ 正しい — 全値を列挙
SharedGroupRole _parseRole(dynamic roleData) {
  if (roleData is String) {
    switch (roleData.toLowerCase()) {
      case 'owner':   return SharedGroupRole.owner;
      case 'manager': return SharedGroupRole.manager;  // ← 必須
      case 'member':  return SharedGroupRole.member;
      default:        return SharedGroupRole.member;
    }
  }
  return SharedGroupRole.member;
}

// ❌ NG — 'manager' ケース欠落。Firestore から読み込むと member に変換される
```

### ロール変更後のプロバイダ invalidate

メンバーのロールを変更した後は **必ず両方** を invalidate すること。

```dart
// ✅ 正しい
ref.invalidate(selectedGroupNotifierProvider);
ref.invalidate(allGroupsProvider);  // ← グループ一覧タイルの再描画に必要

// ❌ selectedGroupNotifierProvider だけでは allGroups を参照するタイルが更新されない
```

### `ConsumerStatefulWidget` でのロール表示

`widget.member` は外部から渡された初期値であり、ロール変更後は古いままになる。
表示には `ref.watch(allGroupsProvider)` から取得した最新メンバーを使うこと。

```dart
// ✅ 正しい
final currentMember = group?.members?.firstWhere(
  (m) => m.memberId == widget.member.memberId,
  orElse: () => widget.member,
) ?? widget.member;
subtitle: Text(_getRoleLabel(currentMember.role));

// ❌ widget.member.role は更新されないため表示が古いまま
subtitle: Text(_getRoleLabel(widget.member.role));
```

---

## 8. 禁止事項まとめ

- `updateSharedList()` でアイテムの全件置換更新
- 権限チェック（`ownerUid` / `allowedUid`）なしの更新
- `invalidate()` せずに `FutureProvider` を再利用
- `runTransaction()` のオフライン使用（Windows では abort クラッシュ）
- Hive 切替直後の空状態を「0件確定」と見なす
- `_parseRole()` で `SharedGroupRole` の一部ケースを省略する（全値列挙必須）
- ロール変更後に `allGroupsProvider` の invalidate を省略する

---

## 9. SharedGroupPage の空状態 UI（2026-05-17 方針転換）

### ⚠️ InitialSetupWidget は SharedGroupPage から廃止済み

`InitialSetupWidget`（`lib/widgets/initial_setup_widget.dart`）は `SharedGroupPage` で使用していたが、
グループ0→1 遷移時に `_dependents.isEmpty` assertion error（赤画面）を引き起こすため **2026-05-17 に廃止**。

**廃止理由**: `when(data: (g) => g.isEmpty ? InitialSetupWidget() : GroupListWidget())` パターンは、
グループ作成後のウィジェットツリー急速置換が Riverpod の依存関係クリーンアップと衝突する。

### 現行パターン（正しい実装）

```dart
// ✅ SharedGroupPage: グループ数に関わらず常に GroupListWidget を表示
// 空状態テキスト（作成 or QRスキャンを促す案内）は GroupListWidget 内が担当
return Scaffold(
  body: const SafeArea(
    child: Padding(padding: EdgeInsets.all(16.0), child: GroupListWidget()),
  ),
  floatingActionButton: ...,
);

// ❌ 禁止 — InitialSetupWidget との切り替えは赤画面の原因
body = groups.isEmpty ? const InitialSetupWidget() : const SafeArea(child: GroupListWidget());
```

### FAB の有効/無効制御

シングルモードでグループが1件以上ある場合、FABをグレーアウトして追加操作を抑制する。

```dart
final isSingle = ref.watch(appUIModeProvider) == AppUIMode.single;
final groupCount = ref.watch(allGroupsProvider).valueOrNull?.length ?? 0;
final fabDisabled = isSingle && groupCount >= 1;

// FABのonPressedをnullにするとFlutterが自動でグレーアウト
FloatingActionButton(
  onPressed: fabDisabled ? null : () { /* QRスキャン */ },
  ...
),
FloatingActionButton.extended(
  onPressed: fabDisabled ? null : () => _showCreateGroupDialog(context),
  backgroundColor: fabDisabled ? Colors.grey.shade300 : Colors.blue,
  foregroundColor: fabDisabled ? Colors.grey.shade500 : Colors.white,
  ...
),
```

| 状態                            | FAB                         |
| ------------------------------- | --------------------------- |
| シングルモード・グループ0件     | ✅ 有効（青・タップ可）     |
| シングルモード・グループ1件以上 | 🔘 グレーアウト・タップ不可 |
| マルチモード                    | ✅ 常時有効                 |

### グループ作成フロー

### シングルモードのデフォルトリスト自動作成

シングルモードでグループを作成した後、グループにリストが1件もない場合は「買い物リスト」を自動作成してカレントに設定する。

**自動作成の2つのトリガー:**

1. **`SingleGroupCreationDialog._create()`**: 新規サインアップ時のグループ作成後にリストも作成。`createNewGroup()` 完了後にダイアログが unmount されていても `ref.read()` は ProviderContainer に直接アクセスするため続行可。`Navigator.pop()` のみ `if (mounted)` で保護する。

2. **`SharedListPage._tryRestoreCurrentListInSingleMode()`**: ページ表示時にカレントリストが未設定の場合に復元を試みる。グループにリストが0件の場合はデフォルトリストを自動作成する（`GroupCreationWithCopyDialog` 経由でグループを作成した場合のフォールバック）。

```dart
// ✅ _tryRestoreCurrentListInSingleMode のリスト0件ケース
if (groupLists.isEmpty) {
  final uid = ref.read(authStateProvider).valueOrNull?.uid;
  if (uid == null) return;
  if (!mounted) return;
  final newList = await repository.createSharedList(
    ownerUid: uid,
    groupId: selectedGroupId,
    listName: '買い物リスト',
  );
  await ref.read(currentListProvider.notifier).selectList(newList, groupId: selectedGroupId);
  return;
}
```

> ⚠️ **アンチパターン**: `createNewGroup()` の直後に `if (!mounted) return;` でリスト作成をスキップしない。
> `ref.read()` は unmount 後も有効。`mounted` チェックが必要なのは Flutter UI 操作（`Navigator`・`setState`・`ScaffoldMessenger`）のみ。

### createNewGroup() — state への追加前に重複チェック必須

`AllGroupsNotifier.createNewGroup()` で state を更新する際は、必ず `groupId` の重複チェックを行うこと。

```dart
// ❌ 禁止 — 重複チェックなし（二重タップや非同期重複で同一グループが追加される）
state = AsyncData([...currentGroups, newGroup]);

// ✅ 正しい — groupId ベースで重複確認後に追加
if (!currentGroups.any((g) => g.groupId == newGroup.groupId)) {
  state = AsyncData([...currentGroups, newGroup]);
}
```

---

## 10. アイテム名暗号化ルール（2026-08 追加）

SharedItem の `name` は、グループ鍵が存在する場合は **Firestore 上でのみ暗号文** とする。
暗号化・復号は Firestore との境界（`FirestoreSharedListRepository`）だけで行い、
それより上の層（`HybridSharedListRepository`・Hive・UI）は常に平文で扱う（2026-10 変更）。

### 鍵の最新化（必須）

- Firestore から読む直後・書く直前に、`GroupKeyExchangeService.ensureFreshGroupKey` でローカル鍵が
  `SharedGroups.activeKeyVersion` と一致するかを確認し、未取得・旧世代なら `keyExchangeEvents` から解決する
- グループ共有フィールド（members[].name/contact, ownerName/ownerEmail）も同様に、
  `GroupKeyServiceFieldCipher.primeKey` が復号前に鍵を最新化する
- 画面ごとに鍵解決を呼ばなくても復号できることを前提とする（鍵の作成・ローテーションは
  オーナー処理として `ensureGroupKeyAvailable` に残す）

### 保存時（必須）

- 実装層: `FirestoreSharedListRepository`（全書き込み経路: `updateSharedList` / `saveSharedListWithId` /
  `addSingleItem*` / `updateSingleItem*` / `addItemToList`）
- ルール:
  - 鍵未設定: 平文のまま保存
  - 鍵設定済み: `name` を暗号化して Firestore へ保存
  - 既に暗号化済みの値は二重暗号化しない

### 読み出し時（必須）

- 実装層: `FirestoreSharedListRepository`（`getSharedListById` / `getSharedListsByGroup` / `watchSharedList` など）
- ルール:
  - 暗号化形式の `name` を現行鍵で復号し、失敗したら1世代前の鍵で復号する
  - 復号失敗時はクラッシュさせず、ログ出力して暗号文のまま返す（書き戻し時に二重暗号化されない）
  - 暗号文は毎回異なるため、名前の比較（権限判定など）は必ず復号した平文同士で行う

### Hive（ローカルキャッシュ）

- Hive には平文を保存する（Firestore リポジトリで復号済みのデータをキャッシュする）
- 旧バージョンで残った暗号文は `HivePlaintextMigrationService` が起動時に1回だけ平文化する

### 平文・旧鍵アイテムの再暗号化

- 読み込み時に「鍵設定済みなのに平文」「旧鍵でしか復号できない」アイテムを検出したら、
  `FirestoreSharedListRepository` が現行鍵で暗号化し、`items.{itemId}.name` だけを書き戻す
  （リスト全体を上書きしないため、他端末の同時編集を消さない）
- 鍵ローテーション後の再暗号化は、グループ配下のリストを読み直すことで行う
  （`reencryptSharedItemsForGroup` はこの読み直しを行う）

### 鍵ローテーション時のメンバー回復

- 有効な鍵は `SharedGroups.activeKeyVersion`、各 `keyExchangeEvents/{memberUid}.keyVersion`、`confirmedKeyVersion` がすべて一致し、かつ `status == confirmed` の場合だけ利用可能とする
- 現行版より古い交換イベントを検出したメンバーはローカル鍵を無効化し、`status: stale`、期待する版数を記録する
- オーナーが現行鍵 `vN` を保持した状態で `vN+1` へローテーションする場合、`keyRecoveryEnvelopes/N-to-N+1` に次鍵を旧鍵でラップして保存する
- 回復エンベロープは現時点で許可されているメンバーだけが読み取れ、期限は作成から24時間とする
- メンバーはローカルに `vN` を持つ場合のみエンベロープを復号して `vN+1` を保存し、自身の交換イベントを現行版の `confirmed` に更新できる
- エンベロープが存在しない、期限切れ、または旧鍵がない場合は、オーナーからの通常の再配布を待つ

### 鍵ローテーションの実行条件（2026-10 追加）

- ローテーションは `GroupKeyRotationService.rotateSafely` で行う（手動の「鍵の再作成」も同じ）
- 端末は1世代前の鍵までしか保持しないため、時間間隔ではなく
  「平文・旧鍵のデータを現行鍵へ揃え終えたこと」を条件にする。揃えられなければ
  `GroupKeyRotationBlockedException` で見送る
- ローテーション後はデータを新しい鍵へ揃え、抜けたメンバーの `keyExchangeEvents` を削除する
- 抜けたメンバー（`keyExchangeEvents` はあるが `allowedUid` にいない）はオーナー端末で検出し、
  自動でローテーションする（`rotateIfMembersDeparted`）
  - オーナーによる削除・退出リクエストの処理: その場で実行
  - 自主退出・アカウント削除: オーナーが次にグループへアクセスした時点（5分に1回まで）
- 削除したメンバーが `allowedUid` に残っている間は、回復エンベロープを読めてしまうため
  ローテーションしない（反映を待ち、間に合わなければ次回に再試行）

### 禁止事項

- UI 層・Hybrid 層で暗号化・復号する（Firestore リポジトリの境界以外で扱わない）
- Hive や SharedPreferences にアイテム名の暗号文、または鍵と無関係な平文の写しを保存する
- 暗号化判定なしで毎回暗号化し、二重暗号化を発生させる
- 再暗号化のためにリスト全体を上書きし、他端末の同時編集を消す
- `status: confirmed` だけで鍵を利用可能と判定する（確認済み版数とグループ現行版の一致確認を省略する）
