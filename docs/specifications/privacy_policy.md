# プライバシーポリシー

**最終更新日: 2026年12月24日**

[English Version](#english-version)

GoShopping（以下「本アプリ」）は、木之本すもも企画（以下「運営者」）が提供する買い物リスト・TODOリスト共有アプリケーションです。本プライバシーポリシーは、本アプリにおける個人情報の取り扱いについて説明します。

## 1. 収集する情報

### 1.1 アカウント情報

- メールアドレス
- パスワード（暗号化して保存）
- ディスプレイネーム（任意設定）

### 1.2 アプリ利用情報

- グループ情報（グループ名、メンバー情報）
- リスト情報（リスト名、アイテム情報）※買い物リストモードおよびTODOリストモードの両方を含む
- アプリ設定情報（表示モード、通知設定など）

### 1.3 デバイス情報

- デバイスモデル
- OS バージョン
- アプリバージョン
- クラッシュレポート（エラー発生時）※Windows 版では、エラー発生時のアプリ画面のスクリーンショットを含みます

### 1.4 購入情報

- Premium プランの購入状況（商品、有効期限、ストアの取引識別子など）
- 家族特典クーポンの利用状況（発行者と利用者のディスプレイネームを含む）

クレジットカード番号などの決済情報は App Store / Google Play が取り扱い、本アプリは取得しません。

### 1.5 広告に関する情報（Android / iOS）

- 広告への同意状況
- Google AdMob が広告配信のために取得する情報（広告識別子、IPアドレス、端末情報、広告の表示・操作状況など）

## 2. 情報の利用目的

### 2.1 サービス提供

- ユーザー認証
- 買い物リスト・TODOリストの保存・同期
- グループメンバー間の共有機能
- 通知配信
- 購入の確認と Premium プランの提供

### 2.2 サービス改善

- アプリの安定性向上
- バグ修正
- 機能改善

### 2.3 広告配信

- 広告の表示
- 広告パフォーマンスの測定

#### 広告表示のポリシー

Free プランでは、Android / iOS 版のホーム画面とグループ一覧にバナー広告を表示します。Premium プランでは広告を表示しません。インタースティシャル広告（全画面広告）は現在表示していません。

#### 広告への同意

欧州経済領域（EEA）・英国など、法令で同意の確認が必要な地域では、広告の表示前に同意フォームを表示します。同意内容の変更や取り消しは、アプリ内「設定」の「広告のプライバシー設定」から行えます（対象地域のみ表示されます）。

## 3. 情報の保存場所

### 3.1 Firebase サービス（Google Cloud Platform）

- 認証情報: Firebase Authentication
- アプリデータ: Cloud Firestore
- バックアップ: Cloud Storage for Firebase
- クラッシュレポート（Android/iOS）: Firebase Crashlytics
- クラッシュレポート（Windows）: Sentry
- データセンター: 東京リージョン（asia-northeast1）※Cloud Firestore

#### Cloud Firestore に保存される具体的なデータ

以下のデータが Cloud Firestore に保存されます。

| データ種別     | 保存内容                                      |
| -------------- | --------------------------------------------- |
| アカウント情報 | メールアドレス、ディスプレイネーム            |
| グループ情報   | グループ名、グループID、メンバーのUID・役割。メンバーの表示名・連絡先（メールアドレスなど）はグループ鍵で暗号化 |
| 買い物リスト   | リスト名、各アイテムの購入状態                |
| 共有アイテム   | `name` はグループ鍵で暗号化済み、復号後に表示 |
| 鍵交換データ   | `encryptedGroupKey` などの暗号鍵情報          |
| ホワイトボード | 描画ストロークデータ                          |
| 通知履歴       | 通知本文、送受信者UID、タイムスタンプ         |
| 購入情報       | 購入プラン、商品、有効期限、取引識別子、家族特典の利用状況 |
| 広告の同意状況 | 同意の状態、広告表示の可否、OSの種類（Android / iOS） |

### 3.2 ローカルストレージ（デバイス内）

- オフライン時のキャッシュデータ
- アプリ設定情報

## 4. 情報の共有

### 4.1 データの隔離

Cloud Firestore に保存されたデータは **本アプリのプロジェクト専用のデータベースに格納されており、他のアプリやサービスとは隔離されています**。本アプリとは無関係の第三者サービスや他のアプリが当該データベースに直接アクセスすることはできません。

### 4.2 共有する場合

本アプリは以下の場合を除き、個人情報を第三者に提供しません。

- **ユーザーの同意がある場合**: グループ招待機能を利用した場合
- **法令に基づく場合**: 法的要請がある場合

### 4.3 将来的なデータ活用について

将来的に、流通・小売業者など外部サービスへの統計データ（購買傾向・人気アイテムの集計など）の提供を検討する可能性があります。その際は**個人を特定できない形に加工したうえで**提供し、実施前に**改めてユーザーの同意を取得します**。同意なしに統計データを外部提供することはありません。

### 4.4 第三者サービス

#### Firebase（Google LLC）

- 目的: ユーザー認証、データ保存、クラッシュレポート、不正アクセスの防止（App Check）
- プライバシーポリシー: <https://firebase.google.com/support/privacy>

#### AdMob（Google LLC）

- 目的: 広告配信、広告への同意の管理
- プライバシーポリシー: <https://support.google.com/admob/answer/6128543>

#### App Store（Apple Inc.）/ Google Play（Google LLC）

- 目的: Premium プランの決済、購入の確認

#### Sentry（Functional Software, Inc.）

- 目的: クラッシュレポート・エラー監視（主に Windows 環境）
- 収集情報: クラッシュ発生時のスタックトレースとアプリ画面のスクリーンショット、動作性能の情報、デバイス情報、OSバージョン、アプリバージョン
- プライバシーポリシー: <https://sentry.io/privacy/>

### 4.5 運営者によるアクセス

運営者（システム管理者）がユーザーデータにアクセスする目的は、**デバッグ・障害対応（バグの原因調査、クラッシュ解析など）およびバックアップ運用に限定されます**。マーケティング利用・第三者への販売・目的外の分析など、上記以外の目的でユーザーデータにアクセスすることはありません。

アクセスする場合も以下の目的の範囲内のみです。

- **デバッグ・障害対応**: バグ原因調査、クラッシュログ解析、不具合再現
- **バックアップ運用**: データの安全性確保、バージョンアップ時のスキーマ移行
- **セキュリティ監査**: 不正利用の検出、脆弱性対応
- **ユーザーサポート**: 問い合わせ対応時の事実確認（ユーザーの要請がある場合のみ）

これらのアクセスは暗号化された通信で行われ、アクセスログが記録されます。個人情報は必要最小限のみ閲覧し、第三者への提供や目的外利用は一切行いません。

## 5. データの保持期間

- **アカウント情報**: アカウント削除まで
- **買い物リストデータ**: ユーザーが削除するまで
- **クラッシュレポート**: 90日間
- **ローカルキャッシュ**: サインアウト、アカウント削除、またはアプリアンインストールまで
- **バックアップ**: グループ（リスト・ホワイトボードを含む）と通知のデータを毎日バックアップし、約5日間保管した後に削除
- **購入の確認記録**: 不正利用の防止と返金などの対応のため、アカウント削除後も保管

## 6. データの削除

### 6.1 アカウント削除

ユーザーはいつでもアカウントを削除できます。アカウント削除後、以下のデータが削除されます。

- アカウント情報
- オーナーになっているグループと、その中のリスト・アイテム・ホワイトボード
- 参加しているグループ内の、自分のメンバー情報と個人用ホワイトボード
- 通知履歴

他の人がオーナーのグループに追加したリストやアイテムは、そのグループのメンバーのために残ります。バックアップと購入の確認記録の扱いは「5. データの保持期間」のとおりです。

### 6.2 削除方法

#### アプリ内からの削除（推奨）

1. アプリ内「設定」→「アカウントを削除」を選択
2. 削除確認ダイアログで「削除」を選択
3. 最終確認で「完全に削除」を選択
4. パスワードを入力して再認証
5. 即座にアカウントとデータが削除されます

#### メールでの削除依頼

アプリにアクセスできない場合は、以下の方法でもお問い合わせいただけます:

1. **メール**: <support@sumomo-planning.net>（開発責任者: maya27AokiSawada）にアカウント削除のご依頼を送信
2. **件名**: 「GoShopping アカウント削除依頼」
3. **記載事項**: 登録メールアドレス

通常、ご連絡から3営業日以内にアカウントとデータを削除いたします。

## 7. セキュリティ

本アプリは以下のセキュリティ対策を実施しています。

- パスワードの暗号化保存
- 共有アイテム名、メンバーの表示名・連絡先、グループ鍵の暗号化保存
- 鍵交換時の復号・再暗号化の制御
- 通信の暗号化（HTTPS/TLS）
- Firebase Security Rules によるアクセス制御
- 定期的なセキュリティ更新

### 7.1 データのアクセス制御

Cloud Firestore に保存されたデータへのアクセスは Firebase Security Rules により厳格に制御されています。

- **グループデータ（グループ名・リスト名など）**: そのグループに所属するメンバー（`allowedUid` に登録されたユーザー）のみ読み書きが可能です。グループに参加していないユーザーは一切アクセスできません。
- **共有アイテム名**: グループ鍵を用いて暗号化された値として保存され、必要時のみ復号して表示します。平文の `name` が保存されることは原則ありません。
- **鍵交換データ**: `encryptedGroupKey` などの鍵配布情報は、各メンバー固有の秘密情報で復号可能な形式で保存されます。
- **ユーザープロファイル（メールアドレス・ディスプレイネーム）**: 本人のみ読み書きが可能です。
- **通知データ**: 送信先として指定されたユーザー本人のみ読み取りが可能です。
- **システム管理者（開発者）によるアクセス**: §4.5 に記載した目的に限り、最小限の範囲でアクセスします。

### 7.2 ディスプレイネームについて

ディスプレイネームはグループメンバー全員に表示されます。プライバシー保護のため、**本名ではなくニックネームの使用を強く推奨します**。本名を設定した場合でも本アプリの機能は正常に動作しますが、グループを共有するすべてのメンバーにその名前が表示されることをご了承ください。

## 8. 子どものプライバシー

本アプリは13歳未満の子どもを対象としていません。13歳未満の子どもの個人情報を意図的に収集することはありません。

## 9. 権利

ユーザーには以下の権利があります。

- 個人情報の開示請求
- 個人情報の訂正請求
- 個人情報の削除請求
- 個人情報の利用停止請求

## 10. プライバシーポリシーの変更

本プライバシーポリシーは、法令の変更やサービス内容の変更に伴い、予告なく変更される場合があります。重要な変更がある場合は、アプリ内で通知します。

## 11. お問い合わせ

本プライバシーポリシーに関するご質問は、以下の連絡先までお願いします。

**運営者**: 木之本すもも企画
**メールアドレス**: <info@sumomo-planning.net>
**開発責任者**: maya27AokiSawada
**開発者メール**: support@sumomo-planning.net
**GitHub**: <https://github.com/maya27AokiSawada/go_shop>

---

## プライバシーポリシー（英語版 / English Version）

<a id="english-version"></a>

# Privacy Policy

**Last Updated: December 24, 2026**

GoShopping (hereinafter "the App") is a shopping list and TODO list sharing application provided by Kinomoto Sumomo Planning (hereinafter "the Operator"). This Privacy Policy explains how we handle personal information in the App.

## 1. Information We Collect

### 1.1 Account Information

- Email address
- Password (encrypted storage)
- Display name (optional)

### 1.2 App Usage Information

- Group information (group names, member information)
- List information (list names, item information) ※ Includes both Shopping List mode and TODO List mode
- App settings (display mode, notification settings, etc.)

### 1.3 Device Information

- Device model
- OS version
- App version
- Crash reports (when errors occur). On Windows, these include a screenshot of the app screen at the time of the error

### 1.4 Purchase Information

- Premium plan purchase status (product, expiration date, store transaction identifiers, etc.)
- Family benefit coupon usage (including the display names of the issuer and the people using it)

Payment details such as credit card numbers are handled by the App Store / Google Play and are never obtained by the App.

### 1.5 Advertising Information (Android / iOS)

- Ad consent status
- Information collected by Google AdMob to deliver ads (advertising identifier, IP address, device information, ad views and interactions, etc.)

## 2. How We Use Information

### 2.1 Service Provision

- User authentication
- Shopping list storage and synchronization
- Sharing features among group members
- Notification delivery
- Purchase verification and provision of the Premium plan

### 2.2 Service Improvement

- App stability enhancement
- Bug fixes
- Feature improvements

### 2.3 Advertising

- Display of ads
- Ad performance measurement

#### Ad Display Policy

On the Free plan, the Android / iOS app shows banner ads on the home screen and the group list. No ads are shown on the Premium plan. Interstitial (full-screen) ads are not currently shown.

#### Ad Consent

In regions where consent is legally required, such as the European Economic Area (EEA) and the United Kingdom, a consent form is shown before ads are displayed. You can change or withdraw your consent from the ad privacy settings in the app's Settings screen (shown only in applicable regions).

## 3. Where Information Is Stored

### 3.1 Firebase Services (Google Cloud Platform)

- Authentication: Firebase Authentication
- App data: Cloud Firestore
- Backups: Cloud Storage for Firebase
- Crash reports (Android/iOS): Firebase Crashlytics
- Crash reports (Windows): Sentry
- Data center: Tokyo region (asia-northeast1) for Cloud Firestore

#### Data Specifically Stored in Cloud Firestore

The following data is stored in Cloud Firestore:

| Data Type           | Content                                                |
| ------------------- | ------------------------------------------------------ |
| Account information | Email address, display name                            |
| Group information   | Group name, group ID, member UIDs and roles. Member display names and contact details (such as email addresses) are encrypted with the group key |
| Shopping lists      | List names, purchase status of each item               |
| Shared items        | `name` is encrypted with the group key and shown after decryption |
| Key exchange data   | Encryption key information such as `encryptedGroupKey` |
| Whiteboard          | Drawing stroke data                                    |
| Notifications       | Notification message, sender/recipient UIDs, timestamp |
| Purchase information | Plan, product, expiration date, transaction identifiers, family benefit usage |
| Ad consent status   | Consent state, whether ads can be shown, OS type (Android / iOS) |

### 3.2 Local Storage (On Device)

- Offline cache data
- App settings

## 4. Information Sharing

### 4.1 Data Isolation

Data stored in Cloud Firestore is **stored in a database dedicated exclusively to this app's project and is isolated from all other apps and services**. Third-party services or other apps unrelated to this app cannot directly access this database.

### 4.2 When We Share

We do not provide personal information to third parties except in the following cases:

- **With user consent**: When using group invitation features
- **Legal requirements**: When legally required

### 4.3 Future Data Utilization

We may consider providing statistical data (such as purchase trends or popular item aggregates) to external services such as distribution or retail operators in the future. In such cases, data will be **anonymized so that individuals cannot be identified**, and **we will obtain your explicit consent before doing so**. We will never share statistical data with external parties without your consent.

### 4.4 Third-Party Services

The App uses the following services:

#### Firebase (Google LLC)

- Purpose: User authentication, data storage, crash reporting, prevention of unauthorized access (App Check)
- Privacy Policy: <https://firebase.google.com/support/privacy>

#### AdMob (Google LLC)

- Purpose: Ad delivery and ad consent management
- Privacy Policy: <https://support.google.com/admob/answer/6128543>

#### App Store (Apple Inc.) / Google Play (Google LLC)

- Purpose: Payment for the Premium plan and purchase verification

#### Sentry (Functional Software, Inc.)

- Purpose: Crash reporting and error monitoring (primarily for Windows)
- Information collected: Stack traces and a screenshot of the app screen at crash time, performance data, device information, OS version, app version
- Privacy Policy: <https://sentry.io/privacy/>

### 4.5 Operator Access

The operator (system administrator) accesses user data **solely for the purposes of debugging and incident response (e.g., investigating bug causes, analyzing crash logs) and backup operations**. User data will never be accessed for marketing purposes, sold to third parties, or analyzed for any purpose other than those stated above.

When access is required, it is strictly limited to the following purposes:

- **Debugging & Incident Response**: Bug investigation, crash log analysis, issue reproduction
- **Backup Operations**: Ensuring data safety, schema migration during version upgrades
- **Security Audits**: Detection of unauthorized use, vulnerability response
- **User Support**: Fact-checking when responding to inquiries (only upon user request)

These accesses are conducted via encrypted communication and access logs are recorded. Personal information is accessed only to the minimum extent necessary and is never provided to third parties or used for purposes other than those stated.

## 5. Data Retention Period

- **Account information**: Until account deletion
- **Shopping list data**: Until deleted by user
- **Crash reports**: 90 days
- **Local cache**: Until sign-out, account deletion, or app uninstallation
- **Backups**: Group data (including lists and whiteboards) and notifications are backed up daily, and backups are deleted after about 5 days
- **Purchase verification records**: Kept after account deletion to prevent abuse and handle refunds and similar matters

## 6. Data Deletion

### 6.1 Account Deletion

Users can delete their account at any time. After account deletion, the following data will be deleted:

- Account information
- Groups you own, including the lists, items, and whiteboards in them
- Your member information and your personal whiteboard in groups you joined
- Notification history

Lists and items you added to groups owned by others remain for the members of those groups. Backups and purchase verification records are handled as described in "5. Data Retention Period".

### 6.2 Deletion Method

#### In-App Deletion (Recommended)

1. Go to "Settings" → "Delete Account" in the app
2. Select "Delete" in the confirmation dialog
3. Select "Delete permanently" in the final confirmation
4. Enter your password for re-authentication
5. Your account and data will be deleted immediately

#### Deletion Request by Email

If you cannot access the app, you can also contact us using the following method:

1. **Email**: Send an account deletion request to <support@sumomo-planning.net>
2. **Subject**: "GoShopping Account Deletion Request"
3. **Required Information**: Your registered email address

We will delete your account and data within 3 business days of receiving your request.

## 7. Security

The App implements the following security measures:

- Encrypted password storage
- Encrypted storage of shared item names, member display names and contact details, and group keys
- Control of decryption and re-encryption during key exchange
- Encrypted communication (HTTPS/TLS)
- Access control via Firebase Security Rules
- Regular security updates

### 7.1 Data Access Control

Access to data stored in Cloud Firestore is strictly controlled by Firebase Security Rules.

- **Group data (group names, list names, etc.)**: Only members belonging to that group (users registered in `allowedUid`) can read or write. Users not in the group have no access whatsoever.
- **Shared item names**: Stored encrypted with the group key and decrypted only when needed for display.
- **Key exchange data**: Key distribution information such as `encryptedGroupKey` is stored in a form that each member can decrypt.
- **User profile (email address, display name)**: Accessible only by the account holder.
- **Notification data**: Only the intended recipient can read their own notifications.
- **System administrator (developer) access**: Limited to the purposes described in §4.5, with access minimized to what is strictly necessary.

### 7.2 About Display Names

Display names are visible to all members of any group you join. To protect your privacy, **we strongly recommend using a nickname rather than your real name**. The app works normally even if you use your real name, but please be aware that it will be visible to all members of shared groups.

## 8. Children's Privacy

The App is not intended for children under 13. We do not intentionally collect personal information from children under 13.

## 9. Your Rights

Users have the following rights:

- Request disclosure of personal information
- Request correction of personal information
- Request deletion of personal information
- Request suspension of personal information use

## 10. Changes to Privacy Policy

This Privacy Policy may be changed without notice due to legal changes or service updates. Significant changes will be notified within the app.

## 11. Contact

For questions about this Privacy Policy, please contact:

**Operator**: Kinomoto Sumomo Planning
**Email**: <info@sumomo-planning.net>
**Lead Developer**: maya27AokiSawada
**Developer Email**: support@sumomo-planning.net
**GitHub**: <https://github.com/maya27AokiSawada/go_shop>
