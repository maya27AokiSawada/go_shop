# プロジェクト共通指示書（必読）

> **このファイルはすべての実装・修正前に必ず参照すること。**
> ここを破ることが赤画面・再発バグ・データ整合性崩壊の大半の原因となっている。

---

## 1. 基本アーキテクチャ

- **Firestore ファースト・ハイブリッド構成**
  - Firestore = source of truth（唯一の真実）
  - Hive = キャッシュ（read 高速化のみ）
- **認証必須アプリ**（未認証前提の設計・分岐は禁止）
- **Repository パターン**（UI → Provider → Repository / Service の層分離を厳守）
- Riverpod は **Generator 不使用**（従来構文のみ）

### Firebase プロジェクト

- `Flavor.prod`: 本番リリース用。実際の Project ID / App ID / API Key は追跡除外ファイルにのみ保持する
- `Flavor.dev`: 開発・テスト用。実際の Project ID / App ID / API Key は追跡除外ファイルにのみ保持する

ルール:

- 実際の Firebase Project ID や Project Number は tracked code / tracked docs に書かない
- `lib/firebase_options.dart`、`.env`、ネイティブ Firebase 設定ファイルだけに実値を置く
- セットアップ手順は [SETUP.md](../SETUP.md) を参照する

### Hive TypeID 一覧（新規追加時は必ず確認）

| typeId | クラス             |
| ------ | ------------------ |
| 0      | SharedGroupRole    |
| 1      | SharedGroupMember  |
| 2      | SharedGroup        |
| 3      | SharedItem         |
| 4      | SharedList         |
| 6      | UserSettings       |
| 7      | AcceptedInvitation |
| 8      | InvitationStatus   |
| 9      | InvitationType     |
| 10     | SyncStatus         |
| 11     | GroupType          |
| 12     | ListType           |
| 15     | DrawingStroke      |
| 16     | DrawingPoint       |
| 17     | Whiteboard         |

空き番号: 5、13、14、18 以降

---

## 2. 認証フロー（順序厳守）

```text
サインアップ:
  ① SharedPreferences + Hive を全クリア  ← Firebase Auth 登録より先に実行
  ② Firebase Auth.signUp()
  ③ UserPreferencesService.saveUserName()
  ④ user.updateDisplayName()
  ⑤ ref.invalidate(allGroupsProvider) 等
  ⑥ forceSyncProvider で Firestore → Hive 同期

サインイン:
  ① Firebase Auth.signIn()
  ② Firestore からユーザー名取得 → SharedPreferences 保存
  ③ forceSyncProvider（invalidate してから await）
  ④ ref.invalidate(allGroupsProvider)

サインアウト:
  ① SharedPreferences + Hive を全クリア
  ② ref.invalidate() 各 Provider
  ③ Firebase Auth.signOut()  ← 最後
```

---

## 3. Riverpod ルール（CRITICAL）

### 3-1. `AsyncNotifier.build()` 内では `ref.watch()` のみ

```dart
// ✅ 正しい
@override
Future<Data> build() async {
  final auth = ref.watch(authStateProvider).value;
  return fetchData(auth);
}

// ❌ 禁止 — assertion error の原因
@override
Future<Data> build() async {
  final auth = ref.read(authStateProvider).value;
  return fetchData(auth);
}
```

### 3-2. `late final Ref _ref` は使ってはならない

```dart
// ✅ 正しい
Ref? _ref;

@override
Future<Data> build() async {
  _ref ??= ref;  // 初回のみ代入
  return fetchData();
}

// ❌ 禁止 — 2回目の build() で LateInitializationError
late final Ref _ref;

@override
Future<Data> build() async {
  _ref = ref;  // クラッシュ
  return fetchData();
}
```

### 3-3. 命令的な再同期は「invalidate → await future」

```dart
// ✅ 正しい
ref.invalidate(forceSyncProvider);
await ref.read(forceSyncProvider.future);

// ❌ 禁止 — 前回の Future 結果を再利用する可能性がある
await ref.read(forceSyncProvider.future);
```

### 3-4. async / callback 内では `ref.watch()` を使わない

```dart
// ✅ 正しい
Future<void> doSomething() async {
  final auth = ref.read(authStateProvider);
}

// ❌ 禁止 — 依存関係が破壊される
Future<void> doSomething() async {
  final auth = ref.watch(authStateProvider);
}
```

### 3-5. `showDialog()` 内 Consumer では必ず `ref.watch()`

```dart
// ✅ 正しい
showDialog(
  context: context,
  builder: (_) => Consumer(
    builder: (_, ref, __) {
      final auth = ref.watch(authStateProvider).value;
      return AlertDialog(...);
    },
  ),
);

// ❌ 禁止 — ダイアログは特殊なライフサイクル。2回目表示で赤画面になる
showDialog(
  context: context,
  builder: (_) => Consumer(
    builder: (_, ref, __) {
      final auth = ref.read(authStateProvider).value;
      return AlertDialog(...);
    },
  ),
);
```

---

## 4. 頻出アンチパターン（実被害を出したもの）

### ❌ Anti-1: Hive を即時の真実として扱う

ユーザー切替直後の空 Hive をそのまま「0件」と確定してはならない。

```dart
// ❌ 間違い
await hiveService.initializeForUser(newUid);
final groups = await ref.read(allGroupsProvider.future); // 空の Hive を正とする

// ✅ 正しい
await hiveService.initializeForUser(newUid);
ref.invalidate(forceSyncProvider);
await ref.read(forceSyncProvider.future);           // Firestore で復元
await ref.read(allGroupsProvider.notifier).cleanupInvalidHiveGroups();
await ref.read(allGroupsProvider.notifier).refresh();
```

### ❌ Anti-2: 破棄される Widget から async 後に `ref` / `context` を使う

```dart
// ❌ 間違い — Widget が消えた後も ref.invalidate() / Navigator.pop() を呼ぶ
await ref.read(allGroupsProvider.notifier).createNewGroup(groupName);
await ref.read(allGroupsProvider.future);
if (context.mounted) {
  ref.invalidate(allGroupsProvider); // Widget 廃棄後は二次障害を引き起こす
  Navigator.pop(context);
}

// ✅ 正しい — UI は provider watch で自動更新させ、async 後に余計な操作をしない
await ref.read(allGroupsProvider.notifier).createNewGroup(groupName);
await ref.read(allGroupsProvider.future);
// 以降は何もしない
```

### ❌ Anti-3: Firestore write に `.timeout()` を付ける

```dart
// ❌ 間違い — オフラインキュー機能を殺す
await docRef.set(data).timeout(const Duration(seconds: 5));

// ✅ 正しい — SDK のオフラインキューに委任
await docRef.set(data);
```

Hybrid リポジトリでは Firestore 失敗後も **Hive 書き込みは必ず続行**する。

```dart
try {
  await _firestoreRepo!.createGroup(...);
} catch (_) {}
await _hiveRepo.createGroup(...);  // 必ず実行
```

### ❌ Anti-4: `runTransaction()` をオフラインで使う

`runTransaction()` はサーバー応答必須のため、オフライン時に無期限ハングする。
Windows 版では SDK レベルのクラッシュ（abort()）も発生する。
**write-only な処理に transaction は使わない**。

### ❌ Anti-5: 未保存キーを旧バージョンと誤解する

```dart
// ❌ 間違い — 未保存 = 旧版ではない
final version = prefs.getInt(_dataVersionKey) ?? 1;

// ✅ 正しい — 未保存 = 初回起動
if (!prefs.containsKey(_dataVersionKey)) {
  await prefs.setInt(_dataVersionKey, _currentDataVersion);
  return _currentDataVersion;
}
```

### ❌ Anti-6: catch ブロックで二次例外を起こす

```dart
// ❌ 間違い — stackTrace を第2引数に渡してしまう
catch (e, stackTrace) {
  Log.error('failed', stackTrace);  // Log.error の引数順が違う

// ✅ 正しい
catch (e, stackTrace) {
  Log.error('failed: $e', e, stackTrace);
}
```

### ❌ Anti-7: 接続監視で単発失敗を即 offline 判定する

DNS / 名前解決の一時的失敗を即 `offline` にしない。
`offlineFailureThreshold = 2`、`transientRetryDelay` を挟み連続失敗でのみ判定する。

### ❌ Anti-8: `Switch` の更新で現在値を反転する

`Switch` の `onChanged` callback はユーザーの **目標値** を直接渡す。現在値の反転は stale state との race を引き起こす。

```dart
// ✅ 正しい
Switch(
  value: _currentValue,
  onChanged: (newValue) => _setValue(newValue),  // 目標値をそのまま保存
);
```

### ❌ Anti-9: サインイン復元を Hive box 未準備のまま走らせる

`authStateChanges()` は Hive 初期化完了より先に飛ぶことがある。
`forceSyncProvider` / `allGroupsProvider` を触る前に box の open を確認すること。

### ❌ Anti-10: `waitForSafeInitialization()` を省略する

`HybridRepository` の CRUD を呼ぶ前に `waitForSafeInitialization()` を呼ぶ。
Firebase Auth の起動遅延で `_firestoreRepo == null` のまま処理が進むことを防ぐ。

### ❌ Anti-11: `AsyncNotifier.build()` 内で Firestore I/O を行う

`build()` は依存 Provider の変化（グループ切り替えなど）のたびに再実行される。
内部で `getGroupById()` 等を呼ぶと毎回ネットワークアクセスが発生し、スピナーが出続ける。

```dart
// ❌ 間違い — グループ切り替えのたびに Firestore hit
final group = await repository.getGroupById(selectedGroupId);

// ✅ 正しい — 上流 Provider（Hive キャッシュ済み）を watch して同期ルックアップ
final allGroupsAsync = ref.watch(allGroupsProvider);
final groups = allGroupsAsync.value ?? [];
return groups.where((g) => g.groupId == selectedGroupId).firstOrNull;
```

頻度の低い整合性修正（legacy role fix 等）は `build()` 外のメソッドに分離し、
起動時の Firestore 同期完了後に 1 回だけ呼び出す。

### ❌ Anti-12: Firestore の `snapshots()` をそのまま監視に使う

`snapshots()` はエラーが1回起きるとストリームが終わり、自動では再接続しない。
本番も App Check を強制しているため、Play Integrity の判定が一時的に失敗しただけで、
アプリを再起動するまで課金状態やグループの変化が反映されなくなる。
`handleError` や `cancelOnError: false` では監視は続かない。

```dart
// ❌ 間違い — エラー1回で止まったままになる
return _firestore.collection('users').doc(uid).snapshots().map(...);

// ✅ 正しい — エラー時に間隔を空けて購読し直す（lib/utils/retrying_snapshots.dart）
return retryingSnapshots(
  () => _firestore.collection('users').doc(uid).snapshots(),
  label: 'PURCHASE_TYPE',
).map(...);
```

例外: 短時間だけ待つ監視（同期確認の待機など、タイマーで打ち切るもの）や、
エラー時に独自のフォールバックを持つ監視（共有リストの Hive フォールバック、ニュースの既定値）は対象外。

---

## 5. プラットフォーム固有ルール

| 項目                        | Windows                          | Android / iOS |
| --------------------------- | -------------------------------- | ------------- |
| Firestore transaction       | **禁止**（abort クラッシュ）     | 使用可        |
| runTransaction              | **禁止**                         | 使用可        |
| write timeout               | **禁止**                         | **禁止**      |
| Hive ユーザー切替後の即読み | **禁止**（Firestore 復元を待つ） | 要注意        |

---

## 6. Git / Push ルール

- デフォルトは `oneness` ブランチにのみ push
- `main` への push は明示的に指示された場合のみ

## 7. メソッドシグネチャ変更ルール

AI が独断でシグネチャを変更することは **禁止**。
変更が必要な場合は影響箇所を列挙し、ユーザーの承認を得てから実施する。

## 8. 多言語対応（l10n）ルール

**方針**: UI テキストは必ず `lib/l10n/` 経由で管理し、ハードコードは禁止。

### ファイル構成

| ファイル                          | 役割                                            |
| --------------------------------- | ----------------------------------------------- |
| `lib/l10n/app_texts.dart`         | `AppTexts` 抽象クラス（全キー定義）             |
| `lib/l10n/app_texts_ja.dart`      | `AppTextsJa` — 日本語実装                       |
| `lib/l10n/app_texts_en.dart`      | `AppTextsEn` — 英語実装                         |
| `lib/l10n/app_texts_pt.dart`      | `AppTextsPt` — ポルトガル語実装（`AppTextsEn` 継承） |
| `lib/l10n/app_texts_zh_hans.dart` | `AppTextsZhHans` — 中国語簡体字実装（`AppTextsEn` 継承） |
| `lib/l10n/app_texts_zh_hant.dart` | `AppTextsZhHant` — 中国語繁体字（台湾）実装（`AppTextsEn` 継承） |
| `lib/l10n/app_localizations.dart` | `AppLocalizations` シングルトン（言語切替管理） |
| `lib/l10n/l10n.dart`              | エクスポート + `texts` グローバルゲッター       |

### 使用方法

```dart
// ✅ 正しい — l10n.dart を import して texts ゲッターを使う
import 'package:goshopping/l10n/l10n.dart';

Text(texts.createGroup)
Text(texts.memberAddedMsg(member.name))  // 引数付きキー

// または直接 AppLocalizations.current 経由でも可
Text(AppLocalizations.current.createGroup)
```

### 新しいキーの追加手順

1. `app_texts.dart` の `AppTexts` 抽象クラスにキーを追加
2. `app_texts_ja.dart` の `AppTextsJa` に日本語実装を追加
3. `app_texts_en.dart` の `AppTextsEn` に英語実装を追加
   - pt / zh / zh_Hant は `AppTextsEn` を継承しているため、未翻訳のキーは英語で表示される。翻訳できるときは `app_texts_pt.dart` / `app_texts_zh_hans.dart` / `app_texts_zh_hant.dart` にも追加する
4. **ARB ファイルは使用しない**（このプロジェクト独自の実装）

### 対応言語と言語コード

| 言語コード（SharedPreferences `language_code`） | 言語 | 実装クラス |
| ---- | ---- | ---- |
| `ja` | 日本語（既定） | `AppTextsJa` |
| `en` | English | `AppTextsEn` |
| `pt` | Português | `AppTextsPt` |
| `zh` | 中文（简体） | `AppTextsZhHans` |
| `zh_Hant` | 中文（繁體）※台湾の用語 | `AppTextsZhHant` |

- `zh` は従来どおり簡体字のコード。保存済みの設定を壊さないため変更しない
- `AppLocalizations.currentLanguageCode` は `AppTextsEn` のサブクラス（pt / zh / zh_Hant）を `AppTextsEn` より**先に**判定すること（逆にすると全部 `'en'` になる）
- 新しい言語を追加したら `setLanguage()` / `currentLanguageCode` / `supportedLanguages` / `getLanguageName()` と `l10n.dart` の export を更新し、`test/l10n/app_localizations_test.dart` を実行する

### 日本語版・英語版しかないコンテンツ

法的文書へのリンク、日付書式など、日本語版と英語版しか用意していないコンテンツは、**日本語以外の言語ではすべて英語版**を使う。

```dart
// ✅ 正しい
final useJa = AppLocalizations.isJapaneseContent;            // 現在の言語
final useJa = AppLocalizations.usesJapaneseContent(langCode); // 言語コードを受け取る場合

// ❌ 禁止 — pt / zh / zh_Hant が日本語版になる
final isEn = AppLocalizations.currentLanguageCode == 'en';
```

### ニュースの多言語対応

ニュースは Firestore の `firestoreNews` に言語別のドキュメントを置く。内容を更新するときは**全言語を同時に更新する**。

| 言語コード | ドキュメント |
|---|---|
| `ja` | `current_news` |
| `en` | `current_news_eng` |
| `pt` | `current_news_pt` |
| `zh` | `current_news_zh` |
| `zh_Hant` | `current_news_zh_Hant` |

- ドキュメント名の決定は `FirestoreNewsService.documentNameFor()`。翻訳版が未登録の場合は英語版を表示する
- 取得に失敗したときの既定ニュースは日本語版と英語版のみ

### ❌ Anti: UI テキストをハードコードする

```dart
// ❌ 禁止
Text('グループを作成')
Text('Create Group')
logOperationError('グループ名更新', ...)  // 日本語文字列直書き

// ✅ 正しい
Text(texts.createGroup)
logOperationError(texts.opUpdateGroupName, ...)
```

---

## 9. ロギングおよびプライバシー情報の安全な取り扱いルール

### 9-1. アプリ全体での `AppLogger` または `Log` への標準化

- デバッグ・運用ログの出力時には、`print` や外部ライブラリ `logger.d` 等を直接記述することを避け、**`AppLogger` (またはエイリアス `Log`) に標準化**する。
- 例外・クラッシュのキャッチやログ送信時には、必ず例外オブジェクト（`e`）とスタックトレース（`stackTrace`）の両方を `AppLogger.error()` に乗せることで、Sentry/Crashlytics等で十全なトラブルシューティングが行えるよう担保する。

### 9-2. ログ内の個人情報や機密情報のマスク処理（必須）

- 公開レポジトリでの機密保護およびプライバシーコンプライアンス（GDPR等）遵守のため、ログに書き込まれる、またはエラーとしてトラッキングされる個人情報（メールアドレス・表示名・IDの一部等）は、必ず事前にマスク処理を適用する。
- メールアドレスは [lib/utils/app_logger.dart](lib/utils/app_logger.dart) に実装されている `AppLogger.maskEmail(email)` を通して、個人を特定できない形式に変換してからロギングすること。
  - 例: `user@example.com` → `us***@e******.com`
- ユーザーIDや表示名も `AppLogger.maskId` / `AppLogger.maskName` などのメソッドを活用してマスクする。
