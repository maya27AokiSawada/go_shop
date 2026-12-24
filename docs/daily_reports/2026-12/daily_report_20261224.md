# 開発日報 - 2026年12月24日

## 📅 本日の目標

- [x] ビルド目標を `1.2.0+50` に上げ、シングルモードの初期画面をリストページにする
- [x] ニュースを全対応言語の翻訳版に対応させる
- [x] ヘルプ・ドキュメントと実装の食い違いを直す
- [x] フレンド招待を廃止し、オーナーがメンバーを削除できるようにする
- [x] SH 54D で dev 版をデバッグ実行する
- [x] `1.2.0+50` の AAB をビルドする
- [x] Premium の購入を `1.2.0+50` から受け付け、早期優待を上限の緩和だけにする
- [x] FVM の設定を整理する
- [x] iOS の `1.2.0+50` IPA をビルドし、Transporter で App Store Connect にアップロードする
- [ ] `1.2.0+50` を実機（prod）で確認する

---

## 🚀 Mac での続き方

作業ブランチは `sumomo-planning`。コードとドキュメントはすべてプッシュ済み。

```bash
git switch sumomo-planning
git pull --ff-only
flutter --version    # 3.50.1 であること
flutter pub get
```

- **Flutter 3.50.0 で Android をビルドしない。** `.env` が APK / AAB に入らず、起動直後に止まる（詳細は「7. 開発環境」）。
- Git に入らないもの（`.env`、`android/key.properties`、Firebase の設定ファイル、`android/gradle.properties`、`functions/.env.production`）は、Mac 側にあるものを使う。
- **Android の `1.2.0+50` AAB は課金有効化の前にビルドしたもの。** 提出前に Mac か Windows PC で作り直す。AAB は Windows PC の `build/app/outputs/bundle/prodRelease/app-prod-release.aab`（13:14 作成）にだけある。
- 次にすることは、末尾の「次の作業」を上から順に進める。

---

## ✅ 完了した作業

### 1. 初期画面とビルド目標 `1.2.0+50` ✅（`166427a1`）

- サインイン済み・シングルモード・グループ1件以上のとき、起動時にリストページを表示する。それ以外は従来どおりホーム画面。
- SH 54D（dev）でリストページが開くことを確認した。

### 2. ニュースの翻訳版 ✅（`faf7b4d1`）

- 言語別のドキュメント（`current_news_pt` / `current_news_zh` / `current_news_zh_Hant`）を読む。なければ英語版を表示する。
- dev には作成済み。**prod には未作成。**

### 3. アカウント削除で残っていたデータの削除 ✅（`3d3ac49d`）

- 端末のキャッシュ、参加グループのメンバー情報と個人用ホワイトボード、オーナーのグループのストローク・鍵配布データ・招待が残っていた。`AccountDeletionService` にまとめて削除する。
- 実機では未確認。

### 4. バックアップの修正 ✅（`b5e04c09`、prod にデプロイ済み）

**Problem**: 毎日のバックアップに、リストが入っていなかった。

**Cause**: コレクション名の大文字・小文字の違い。読み取りの失敗も無視していた。

**Fix**:

- 収集と復元を `functions/firestore_backup.js` に分け、リスト・ホワイトボードの線・鍵情報を含めた。旧形式のバックアップも復元できる。
- バックアップ関連の3関数だけを prod にデプロイした。

**Result**: テスト73件が成功。エミュレータで、バックアップ → 削除 → 復元の内容が一致した。prod での定期実行（毎日0時）はまだ確認していない。

### 5. メンバー削除とフレンド招待の廃止 ✅（`5fe10947`）

- グループのメンバー管理画面で、オーナーがメンバーのタイルを長押しすると削除できる。Firestore への反映を確認してから、鍵の再作成と通知まで行う（`GroupMemberRemovalService`）。
- 招待画面から招待タイプの選択を外し、常に個別グループ招待にした。データクラスは残している。
- 2台での動作は未確認。dev は Firestore に保存しない部分があるため、prod で確認する。

### 6. アイテム追加が画面に出ない件の修正 ✅（`cca19728`）

**Problem**: dev 版でアイテムを追加しても、リスト画面に出なかった。

**Cause**: Hive への保存は成功していた。dev 版は Firestore の監視を使わず、30秒ごとの読み直しでしか画面を更新していなかった。prod でも、Firestore の監視エラーのあとは同じ動きになることがある。

**Fix**: `HiveSharedListRepository.watchSharedList` が Box の変更を監視し、保存されたらすぐ流す。30秒ごとの読み直しは予備として残した。

- リストの削除だけは、従来どおり最大30秒かかる。ユーザー切り替えなどで Box が一時的に空になったときに、リストの選択が解除されるのを防ぐため。

**Result**: テスト6件を追加した。SH 54D（dev）で、すぐ反映されることを確認した。

### 7. 開発環境（Windows PC） ✅

**`.env` が APK に入らない**

- Flutter 3.50.0 の不具合で、ドットで始まるアセットが落ちる。`NotInitializedError` で `main()` が止まる。3.50.1 で修正されている。
- この PC は 3.50.0 だったため、3.50.1 に更新した。

**Gradle のメモリ不足・差分ビルドの失敗**

- `android/gradle.properties`（Git 管理外）から以前の設定がなくなっていた。9/8 に見直した値を書き戻した。

```properties
org.gradle.jvmargs=-Xmx6g -XX:MaxMetaspaceSize=1g -XX:+UseParallelGC -XX:+HeapDumpOnOutOfMemoryError
kotlin.daemon.jvmargs=-Xmx4g -XX:+UseParallelGC
kotlin.incremental=false
```

- `kotlin.incremental=false` は、pub キャッシュ（C:）とプロジェクト（G:）のドライブが違うために必要。Mac では通常いらない。

**dev のサインイン失敗**

- `Firebase App Check token is invalid` で拒否された。デバッグトークンが未登録で、Authentication の App Check が有効だったため。その後サインインできた。
- アプリのデータを消すとデバッグトークンが変わる。同じエラーが出たら、ログに出るトークンを dev プロジェクトに登録する。

### 8. ドキュメント ✅（`3a3125c5`、`0dbb30c1`）

- ユーザーガイドを 1.2.0 の画面に合わせて書き直し、README などの古い記述を直した。
- プライバシーポリシーとデータ削除の説明を実装に合わせ、公開ページに反映されたことを確認した。
- 公開ページは、`sumomo-planning` へプッシュすると `docs/` から自動で更新される。**`docs/` に書いたものはウェブに公開される。** `main` への反映は不要。

### 9. AAB `1.2.0+50` ✅

```bash
flutter build appbundle --release --flavor prod --dart-define=FLAVOR=prod
```

- versionCode が 50 であること、`.env` が入っていること、リリース用の証明書で署名されていることを確認した。
- 実機では未起動。ストアには未提出。
- ビルド後のコミットはドキュメントだけなので、作り直さずに使える。

### 10. 課金の受付開始と早期登録特典の変更 ✅（`6cc21d77`）

**Problem**: 受付は2027年1月まで開かない設定だった。プレオープン特典が Premium と同じ（広告非表示を含む）になっていた。

**Fix**:

- `SubscriptionSalesConfig.purchasesOpen = true` で、課金開始日より前でも購入を受け付ける。`IAP_SALES_OPEN` は不要。`false` に戻せば従来の動きになる。
- 課金開始日（Firestore の `appConfig/subscription.salesStartDate`、既定 2027-01-01）は、特典の基準日としてだけ使う。
- 早期登録特典（旧プレオープン特典）は、2027年1月31日まで、グループ数・メンバー数の上限だけ Premium と同じにする。広告は消さない（`shouldShowAdsProvider` と `AdService` から特典を外し、広告同意がない場合のマルチモード禁止も特典の利用者に適用する）。
- 特典の文言を5言語で更新し、`premium_plan.md`・`user_guide.md`・`instructions/50_user_and_settings.md` を書き直した。

**Result**: `purchase_service_test` と `test/config` の24件が成功。静的解析はエラーなし。**prod の `salesStartDate` が 2027-01-01 か未確認**（違うと特典の期限が文書とずれる）。

### 11. FVM の整理 ✅（`4b72ce3e`）

- `.fvmrc` を `3.50.1` に更新し、古い `.fvm/fvm_config.json` を削除した。Windows PC のスクリプトと `.vscode/tasks.json` は FVM の `stable` を直接指すので、そのままにした。

### 12. iOS `1.2.0+50` ✅

- iPhone 18 Pro のシミュレータで prod を起動したところ、App Check のデバッグトークンが未登録で Firestore が `permission-denied` になった（dev も同様）。実機・ストア版で確認する方針にした。
- `flutter build ipa --release --flavor prod --dart-define=FLAVOR=prod` で IPA を作成した（36.5MB、1.2.0 / ビルド 50、`.env` 入り）。Transporter でアップロード済み。処理の完了、TestFlight への配信、Sandbox での購入確認はこれから。
- `ios/` の `Podfile.lock`・`project.pbxproj`・`dev.xcscheme` の変更と `swiftpm/` は SwiftPM への自動移行によるもので、コミットしていない（11/21 からの課題）。

---

## 🧪 テスト結果（Flutter 3.50.1）

- 全体テスト: 失敗は `test/utils/retrying_snapshots_test.dart` の1件だけ。実行時間に左右されるテストで、単独では成功する。
- 静的解析: エラーなし。警告は以前からの1件（テスト内の未使用変数）。

---

## 📝 次の作業

1. **バックアップの確認**: 12/25 の0時以降に、`firebase functions:log --only scheduledFirestoreBackup --project prod` で `sharedLists` が1件以上あることを確認する。
2. **AAB の確認**: Windows PC から内部テストに上げ、起動、サインイン、アイテムの同期を確認する。
3. **メンバー削除の確認**: prod の2台で、相手の画面からグループが消え、残ったメンバーの表示が崩れないことを確認する。
4. **アカウント削除の確認**: 消してよいテスト用アカウントで確認する。
5. **ニュース**: prod の Firestore に翻訳版3件を作成する（内容は dev のものを使う）。
6. **ストアの申告**: 「データ セーフティ」と「App のプライバシー」が、新しいプライバシーポリシーと合っているか確認する。
7. **iOS の `1.2.0+50`**: App Store Connect で処理の完了を待ち、TestFlight に配信する。実機の Sandbox で月額・年額の購入、広告が消えないこと（特典の利用者）、上限の緩和を確認する。解約→失効は `appStoreNotifications` の受信待ち。
8. **prod の `salesStartDate`**: `appConfig/subscription.salesStartDate` が 2027-01-01 のままか確認する（早期登録特典の期限 1/31 の基準）。
9. **Android の AAB を作り直す**: 今の AAB は課金有効化の前のビルド。
10. **ドキュメント**: `instructions/30_whiteboard.md` に、実装にない編集ロックの説明が残っている。使われていない `lib/pages/help_page.dart` の扱いも決める。

### Mac で注意すること

- Cloud Functions をデプロイする前に、`functions/.env.production` があることを確認する。Windows PC にはないため、そこから課金関連の関数をデプロイしない。
- iOS の Swift Package Manager 移行の扱いは、11/21 からの課題のまま。`flutter run` が `ios/` のファイルを書き換えたら、意図した変更か確認してからコミットする。
