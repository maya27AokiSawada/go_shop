import 'app_texts.dart';

/// 日本語テキスト実装
class AppTextsJa extends AppTexts {
  // ========================================
  // 共通
  // ========================================
  @override
  String get appName => 'GoShopping';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get edit => '編集';

  @override
  String get close => '閉じる';

  @override
  String get back => '戻る';

  @override
  String get next => '次へ';

  @override
  String get done => '完了';

  @override
  String get loading => '読み込み中...';

  @override
  String get error => 'エラー';

  @override
  String get retry => '再試行';

  @override
  String get confirm => '確認';

  @override
  String get initPreparingApp => 'アプリを準備中...';

  @override
  String get initCheckingData => 'データをチェック中...';

  @override
  String get initPreparingUser => 'ユーザー情報を準備中...';

  @override
  String get initReady => '準備完了';

  @override
  String get initErrorButContinue => '初期化エラーが発生しましたが、続行します';

  @override
  String get initPreparingService => 'サービス準備中...';

  @override
  String get initSyncingGroups => 'グループデータを同期中...';

  @override
  String get yes => 'はい';

  @override
  String get no => 'いいえ';

  // ========================================
  // 認証
  // ========================================
  @override
  String get signIn => 'サインイン';

  @override
  String get signUp => 'アカウント作成';

  @override
  String get signOut => 'サインアウト';

  @override
  String get email => 'メールアドレス';

  @override
  String get password => 'パスワード';

  @override
  String get displayName => 'ディスプレイネーム';

  @override
  String get createAccount => 'アカウントを作成';

  @override
  String get alreadyHaveAccount => '既にアカウントをお持ちですか？';

  @override
  String get dontHaveAccount => 'アカウントをお持ちでないですか？';

  @override
  String get forgotPassword => 'パスワードを忘れた場合';

  @override
  String get emailRequired => 'メールアドレスを入力してください';

  @override
  String get passwordRequired => 'パスワードを入力してください';

  @override
  String get displayNameRequired => 'ディスプレイネームを入力してください';

  @override
  String get invalidEmail => 'メールアドレスの形式が正しくありません';

  @override
  String get passwordTooShort => 'パスワードは6文字以上で入力してください';

  // ========================================
  // グループ
  // ========================================
  @override
  String get group => 'グループ';

  @override
  String get groups => 'グループ一覧';

  @override
  String get createGroup => 'グループを作成';

  @override
  String get editGroup => 'グループを編集';

  @override
  String get deleteGroup => 'グループを削除';

  @override
  String get groupName => 'グループ名';

  @override
  String get groupMembers => 'メンバー';

  @override
  String get addMember => 'メンバーを追加';

  @override
  String get removeMember => 'メンバーを削除';

  @override
  String get owner => 'オーナー';

  @override
  String get member => 'メンバー';

  @override
  String get leaveGroup => 'グループから退出';

  @override
  String get selectGroup => 'グループを選択';

  @override
  String get noGroups => 'グループがありません';

  @override
  String get groupCreated => 'グループを作成しました';

  @override
  String get groupDeleted => 'グループを削除しました';

  @override
  String get groupUpdated => 'グループを更新しました';

  @override
  String get groupNameRequired => 'グループ名を入力してください';

  @override
  String get duplicateGroupName => 'そのグループ名は既に使用されています';

  @override
  String get confirmDeleteGroup => 'このグループを削除してもよろしいですか？';

  // ========================================
  // リスト
  // ========================================
  @override
  String get list => 'リスト';

  @override
  String get lists => 'リスト一覧';

  @override
  String get createList => 'リストを作成';

  @override
  String get editList => 'リストを編集';

  @override
  String get deleteList => 'リストを削除';

  @override
  String get listName => 'リスト名';

  @override
  String get sharedList => '共有リスト';

  @override
  String get selectList => 'リストを選択';

  @override
  String get noLists => 'リストがありません';

  @override
  String get listCreated => 'リストを作成しました';

  @override
  String get listDeleted => 'リストを削除しました';

  @override
  String get listUpdated => 'リストを更新しました';

  @override
  String get listNameRequired => 'リスト名を入力してください';

  @override
  String get duplicateListName => 'そのリスト名は既に使用されています';

  @override
  String get confirmDeleteList => 'このリストを削除してもよろしいですか？';

  @override
  String get defaultShoppingListName => '買い物リスト';

  // ========================================
  // アイテム
  // ========================================
  @override
  String get item => 'アイテム';

  @override
  String get items => 'アイテム一覧';

  @override
  String get addItem => 'アイテムを追加';

  @override
  String get editItem => 'アイテムを編集';

  @override
  String get deleteItem => 'アイテムを削除';

  @override
  String get itemName => 'アイテム名';

  @override
  String get quantity => '数量';

  @override
  String get purchased => '購入済み';

  @override
  String get notPurchased => '未購入';

  @override
  String get noItems => 'アイテムがありません';

  @override
  String get itemAdded => 'アイテムを追加しました';

  @override
  String get itemDeleted => 'アイテムを削除しました';

  @override
  String get itemUpdated => 'アイテムを更新しました';

  @override
  String get itemNameRequired => 'アイテム名を入力してください';

  @override
  String get confirmDeleteItem => 'このアイテムを削除してもよろしいですか？';

  @override
  String get markAsPurchased => '購入済みにする';

  @override
  String get markAsNotPurchased => '未購入にする';

  // ========================================
  // QR招待
  // ========================================
  @override
  String get invitation => '招待';

  @override
  String get inviteMembers => 'メンバーを招待';

  @override
  String get scanQRCode => 'QRコードをスキャン';

  @override
  String get generateQRCode => 'QRコードを生成';

  @override
  String get acceptInvitation => '招待を受け入れる';

  @override
  String get invitationAccepted => '招待を受け入れました';

  @override
  String get invitationExpired => '招待の有効期限が切れています';

  @override
  String get invitationInvalid => '招待が無効です';

  @override
  String get alreadyMember => '既にメンバーです';

  @override
  String get scanningQRCode => 'QRコードをスキャン中...';

  @override
  String get qrCodeGenerated => 'QRコードを生成しました';

  // ========================================
  // 設定
  // ========================================
  @override
  String get settings => '設定';

  @override
  String get profile => 'プロフィール';

  @override
  String get notifications => '通知';

  @override
  String get language => '言語';

  @override
  String get theme => 'テーマ';

  @override
  String get about => 'アプリについて';

  @override
  String get version => 'バージョン';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get termsOfService => '利用規約';

  @override
  String get commercialDisclosure => '特定商取引法に基づく表記';

  @override
  String get subscriptionNotesTitle => 'サブスクリプションに関する注意事項';

  @override
  String get subscriptionNotesBody => '・お支払いは購入確定時にお客様のApple IDアカウントに請求されます。\n'
      '・現在の期間が終了する24時間以上前に自動更新をオフにしない限り、サブスクリプションは自動的に更新されます。\n'
      '・現在の期間が終了する24時間前以内に、更新料がアカウントに請求されます。\n'
      '・購入後、お客様のアカウント設定からサブスクリプションの管理および自動更新をオフにすることができます。';

  @override
  String get subscriptionPreReleaseTitle => 'プレ公開中';

  @override
  String get subscriptionPreReleaseBody =>
      'プレ公開期間中のため、Premiumプランのお申し込みはまだ受け付けていません。';

  @override
  String subscriptionSalesStartNotice(int year, int month) =>
      '課金は$year年$month月開始予定です。';

  @override
  String get preOpenBenefitTitle => 'プレオープン特典を利用中';

  @override
  String preOpenBenefitBody(int year, int month, int day) =>
      'プレオープン期間中にご登録いただいた特典として、$year年$month月$day日までPremium相当の機能（広告非表示・グループ数とメンバー数の上限拡大）をご利用いただけます。';

  @override
  String get premiumPlanTitle => 'Premiumプラン';

  @override
  String get premiumPlanActiveTitle => 'Premiumプランを利用中';

  @override
  String get premiumPlanDetailsLink => 'プラン内容・価格';

  @override
  String get purchaseProcessing => '処理中';

  @override
  String purchaseEnablePremium(String price) => 'Premiumを有効化 ($price)';

  @override
  String purchaseEnablePremiumYearly(String price) =>
      '年払いでPremiumを有効化 ($price)';

  @override
  String get purchaseStoreUnavailable =>
      'ストアに接続できません。ストアアプリのあるAndroidまたはiOS端末でお試しください。';

  @override
  String get purchaseProductUnavailable =>
      'Premium商品をストアから取得できませんでした。購入に使用するストアアカウントとアプリの配布元を確認してください。';

  @override
  String get purchaseRestoreButton => '購入を復元';

  @override
  String subscriptionPreReleaseBlocked(int year, int month) =>
      '現在はプレ公開中のため、Premiumプランを購入できません。課金は$year年$month月開始予定です。';

  @override
  String get purchaseStatusCheckFailed =>
      '購入状態の確認に失敗しました。時間をおいて再度お試しください。';

  @override
  String get purchaseInProgressAtStore => 'ストアで購入手続きを進めています。';

  @override
  String get purchaseFailed => '購入手続きでエラーが発生しました。';

  @override
  String get purchaseRestoreChecking => '購入履歴を確認しています。';

  @override
  String get purchaseRestoreChecked =>
      '購入履歴を確認しました。復元対象がある場合は自動的に反映されます。';

  @override
  String get purchaseRestoreFailed => '購入履歴の復元に失敗しました。';

  @override
  String get purchaseApplyFailed =>
      '購入状態を反映できませんでした。購入の復元をお試しください。';

  @override
  String get purchasePendingConfirmation => '購入処理を確認しています。';

  @override
  String get purchaseEarlyBenefitActivated => '早期ダウンロード特典が有効になりました。';

  @override
  String get purchasePremiumRestored => 'Premiumプランを復元しました。';

  @override
  String get purchasePremiumActivated => 'Premiumプランが有効になりました。';

  @override
  String get purchaseErrorFallback => '購入処理でエラーが発生しました。';

  @override
  String get purchaseCanceled => '購入はキャンセルされました。';

  @override
  String get logout => 'ログアウト';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get confirmDeleteAccount => 'アカウントを削除してもよろしいですか？この操作は取り消せません。';

  // ========================================
  // 通知
  // ========================================
  @override
  String get notification => '通知';

  @override
  String get notificationHistory => '通知履歴';

  @override
  String get markAsRead => '既読にする';

  @override
  String get deleteNotification => '通知を削除';

  @override
  String get noNotifications => '通知がありません';

  @override
  String get notificationSettings => '通知設定';

  @override
  String get enableNotifications => '通知を有効にする';

  // ========================================
  // ホワイトボード
  // ========================================
  @override
  String get whiteboard => 'ホワイトボード';

  @override
  String get whiteboards => 'ホワイトボード一覧';

  @override
  String get createWhiteboard => 'ホワイトボードを作成';

  @override
  String get editWhiteboard => 'ホワイトボードを編集';

  @override
  String get deleteWhiteboard => 'ホワイトボードを削除';

  @override
  String get whiteboardName => 'ホワイトボード名';

  @override
  String get drawingMode => '描画モード';

  @override
  String get scrollMode => 'スクロールモード';

  @override
  String get penColor => 'ペンの色';

  @override
  String get penWidth => 'ペンの太さ';

  @override
  String get eraseAll => '全消去';

  @override
  String get undo => '元に戻す';

  @override
  String get redo => 'やり直す';

  @override
  String get zoom => 'ズーム';

  // ========================================
  // 同期・データ管理
  // ========================================
  @override
  String get sync => '同期';

  @override
  String get syncing => '同期中...';

  @override
  String get syncCompleted => '同期完了';

  @override
  String get syncFailed => '同期に失敗しました';

  @override
  String get manualSync => '手動同期';

  @override
  String get lastSyncTime => '最終同期時刻';

  @override
  String get offlineMode => 'オフラインモード';

  @override
  String get onlineMode => 'オンラインモード';

  @override
  String get dataMaintenance => 'データメンテナンス';

  @override
  String get cleanupData => 'データをクリーンアップ';

  // ========================================
  // エラーメッセージ
  // ========================================
  @override
  String get networkError => 'ネットワークエラーが発生しました';

  @override
  String get serverError => 'サーバーエラーが発生しました';

  @override
  String get unknownError => '不明なエラーが発生しました';

  @override
  String get permissionDenied => '権限がありません';

  @override
  String get authenticationRequired => '認証が必要です';

  @override
  String get operationFailed => '操作に失敗しました';

  @override
  String get tryAgainLater => '後でもう一度お試しください';

  // ========================================
  // 日時・単位
  // ========================================
  @override
  String get today => '今日';

  @override
  String get yesterday => '昨日';

  @override
  String get daysAgo => '日前';

  @override
  String get hoursAgo => '時間前';

  @override
  String get minutesAgo => '分前';

  @override
  String get justNow => 'たった今';

  @override
  String get pieces => '個';

  @override
  String get person => '人';

  @override
  String get people => '人';

  // ========================================
  // アクション確認
  // ========================================
  @override
  String get areYouSure => 'よろしいですか？';

  @override
  String get cannotBeUndone => 'この操作は取り消せません';

  @override
  String get continueAction => '続ける';

  @override
  String get cancelAction => 'キャンセル';

  @override
  String get sharedListAppSubtitle => 'リスト共有アプリ';

  @override
  String get switchToSignIn => 'サインインへ';
  @override
  String get resetPassword => 'パスワードリセット';

  @override
  String get switchToCreateAccount => 'アカウント作成へ';

  @override
  String get rememberEmail => 'メールアドレスを保存';

  @override
  String get forNewUsers => '初めての方へ';

  @override
  String get howToUse => 'アプリの使い方';

  @override
  String get noTasks => 'タスクがありません';

  @override
  String get noShoppingItems => '買い物アイテムがありません';

  @override
  String get privacyAbout => 'プライバシーについて';

  @override
  String get create => '作成';
  @override
  String get update => '更新';
  @override
  String get add => '追加';
  @override
  String get leave => '退出';

  @override
  String get current => 'カレント';
  @override
  String get noCurrentGroup => 'カレントグループが選択されていません';
  @override
  String get loadingGroups => 'グループを読み込み中...';
  @override
  String get preparingGroup => 'デフォルトグループを準備しています';
  @override
  String get groupLoadFailed => 'グループの読み込みに失敗しました';
  @override
  String get createFirstGroupHint => '最初のグループを作成するか\nQRコードをスキャンして参加してください';
  @override
  String get createGroupHint => '右下の ＋ ボタンからグループを作成できます';
  @override
  String initialSetupDesc(String listName) =>
      '$listNameをグループで共有できます。\nまずはグループを作成するか、\nご家族ご友人のグループに参加してください。';
  @override
  String get createFirstGroup => '最初のグループを作成';
  @override
  String get joinGroupByQR => 'QRコードでグループに参加';
  @override
  String get aboutGroups => 'グループについて';
  @override
  String get aboutGroupsDesc =>
      '• グループ内で買い物リストを共有できます\n• 家族、友人、同僚など複数のグループを作成可能\n• QRコードで簡単に招待・参加できます';
  @override
  String get groupNameHint => '例: 家族、友人、会社';
  @override
  String get createGroupFailed => 'グループ作成に失敗しました';
  @override
  String get deleteGroupWarning => 'この操作は取り消せません。\nグループ内のすべてのデータが削除されます。';
  @override
  String get leaveGroupWarning => 'あなたの情報がこのグループから削除されます。\n再度参加するには、招待が必要です。';
  @override
  String get deletingGroup => 'グループを削除中...';
  @override
  String get leavingGroup => 'グループを退出中...';
  @override
  String get leaveRequestSent => '退出リクエストを送信しました。反映後にグループが消えます';
  @override
  String get copyMembersFrom => 'メンバーをコピーする既存グループ (任意):';
  @override
  String get selectGroupHint => 'グループを選択...';
  @override
  String get newGroupNoMembers => '新しいグループ (メンバーなし)';
  @override
  String get selectMembersToCopy => 'コピーするメンバーとその役割を選択:';
  @override
  String get noMembersInGroup => '選択されたグループにはメンバーがいません';
  @override
  String get selectGroupToCopyMembers => '既存グループを選択するとメンバーをコピーできます';
  @override
  String get creatingGroup => 'グループを作成中...';
  @override
  String get manager => '管理者';
  @override
  String get partner => 'パートナー';

  @override
  String get selectGroupFirst => 'グループ画面でグループを選択してください';
  @override
  String get noGroupSelected => 'グループが選択されていません';
  @override
  String get descriptionOptional => '説明（任意）';
  @override
  String get editTask => 'タスクを編集';
  @override
  String get addTask => 'タスクを追加';
  @override
  String get addShoppingItem => '買い物アイテムを追加';
  @override
  String get productName => '商品名';
  @override
  String get purchaseIntervalOptional => '購入間隔（任意）';
  @override
  String get perDay => '日ごと';
  @override
  String get perWeek => '週ごと';
  @override
  String get perMonth => 'ヶ月ごと';
  @override
  String get noRepeatPurchase => '繰り返し購入なし';
  @override
  String get selectDeadlineOptional => '購入期限を選択（任意）';
  @override
  String get quantityRequired => '数量を入力してください';
  @override
  String get quantityInvalid => '数量は1以上の数値を入力してください';
  @override
  String get deadlineMustBeFuture => '期限は本日以降の日付を選択してください';

  // UI管理モード
  @override
  String get managementMode => '管理モード';
  @override
  String get singleModeLabel => 'シングル';
  @override
  String get multiModeLabel => 'マルチ';
  @override
  String get singleModeDesc => 'シングルモード：1グループ・1リストで使用';
  @override
  String get multiModeDesc => 'マルチモード：複数のグループ・リストを管理';
  @override
  String get switchToSingleMode => 'シングルモードに切り替え';
  @override
  String get switchToSingleModeBody =>
      '現在のカレントグループとカレントリストのみ表示されます。\n他のデータは削除されません。';
  @override
  String get switchedToSingleMode => 'シングルモードに切り替えました';
  @override
  String get switchedToMultiMode => 'マルチモードに切り替えました';
  @override
  String get multiModeHint =>
      'グループとリストを複数使いたい場合は、設定から「マルチ」モードに切り替えてください';
  @override
  String get openSettings => '設定を開く';
  @override
  String get groupLimitExceededTitle => 'グループ数がプランの上限を超えています';
  @override
  String groupLimitExceededMessage(int groupCount, int maxGroups) =>
      '現在のプランで使えるグループは$maxGroups個までです（現在$groupCount個）。'
      'リストを使うには、グループを${groupCount - maxGroups}個削除してください'
      '（メンバーとして参加しているグループは退出できます）。';
  @override
  String get listBlockedByGroupLimit =>
      'グループ数が上限を超えているため、リスト画面を開けません';
  @override
  String get openGroupPage => 'グループ画面を開く';
  @override
  String get selectGroupBeforeSwitch => 'グループを選択してからシングルモードに切り替えてください';
  @override
  String get selectListBeforeSwitch => 'カレントリストを選択してからシングルモードに切り替えてください';
  @override
  String get doSwitch => '切り替える';

  // グループメンバー管理
  @override
  String get groupInfo => 'グループ情報';
  @override
  String get inviteOnlyForAdmins => 'メンバーを招待できるのはオーナー、管理者、パートナーのみです';
  @override
  String get errorOccurred => 'エラーが発生しました';
  @override
  String get copyGroupTooltip => 'このグループをコピーして新規作成';
  @override
  String get inviteByQR => 'QRコードで招待';
  @override
  String get inviteByQRDesc => 'QRコードを生成して相手にスキャンしてもらう';
  @override
  String get inviteByEmail => 'メールで招待';
  @override
  String get inviteByEmailDesc => 'メールアドレスを指定して招待を送信';
  @override
  String get addMemberManually => '手動でメンバー追加';
  @override
  String get addMemberManuallyDesc => 'メンバー情報を直接入力';
  @override
  String get enterEmailToInvite => '招待するメールアドレスを入力してください';
  @override
  String get sendInvitation => '招待を送信';
  @override
  String get emailInviteUnavailable => 'メール招待は利用できません。QR招待をご利用ください。';
  @override
  String get enterGroupName => 'グループ名を入力してください';

  // アカウント削除
  @override
  String get reauthRequired => '再認証が必要です';
  @override
  String get reauthDescription => 'セキュリティのため、パスワードを再入力してください。';
  @override
  String get finalConfirmation => '最終確認';
  @override
  String get deleteCompletely => '完全に削除';
  @override
  String get deletingAccount => 'アカウントを削除中...';
  @override
  String get deletingAccountProgress => 'データ削除 → 認証削除';
  @override
  String get authError => '認証エラー';
  @override
  String get wrongPassword => 'パスワードが正しくありません。';
  @override
  String get authFailed => '認証に失敗しました。';

  // QR招待
  @override
  String get qrCodeInvite => 'QRコード招待';
  @override
  String get copyData => 'データをコピー';
  @override
  String get share => '共有';
  @override
  String get processingInvitation => '招待を処理中...';
  @override
  String get cannotScanOwnCode => '自分自身の招待コードはスキャンできません';
  @override
  String get groupInvitation => 'グループ招待';
  @override
  String get accept => '受諾';
  @override
  String get signInRequired => 'サインインが必要です';
  @override
  String get signInRequiredForInvite => 'グループ招待を受諾するにはサインインが必要です。';
  @override
  String get invitationSavedForLater => '招待情報を保存しました。\nサインイン後に自動的に処理されます。';

  // その他UIラベル
  @override
  String get memberListLabel => 'メンバーリスト';
  @override
  String get selectInviteMethod => 'メンバー招待方法を選択';
  @override
  String get noMembers => 'メンバーがいません';
  @override
  String get inviteMemberHint => '右上の + ボタンから\nメンバーを招待してください';
  @override
  String get recommendPortrait => '縦向きでの使用を推奨します';

  // 共通メニュー / AppBar
  @override
  String get errorHistory => 'エラー履歴';
  @override
  String get help => 'ヘルプ';
  @override
  String get versionInfo => 'バージョン情報';

  // 認証パネル
  @override
  String get loginOrRegister => 'ログイン・新規登録';
  @override
  String get login => 'ログイン';
  @override
  String get register => '新規登録';
  @override
  String get saveEmail => 'メールアドレスを保存する';
  @override
  String get enterUserName => 'ユーザー名を入力してください';

  // アカウント削除（追加）
  @override
  String get deletionComplete => '削除完了';
  @override
  String get deletionFailed => '削除失敗';
  @override
  String get deleteAccountAndData => 'アカウントと全てのデータを完全に削除します';
  @override
  String get cannotUndoWarning => '⚠️ この操作は取り消せません';

  // ボトムナビ / ホーム
  @override
  String get home => 'ホーム';
  @override
  String get signedOut => 'ログアウトしました';
  @override
  String get signOutError => 'ログアウトエラー';
  @override
  String get displayNameHint => '例: 太郎';
  @override
  String get displayNameHelper => 'グループメンバーに表示される名前です';
  @override
  String get passwordHint => '6文字以上';
  @override
  String welcomeUser(String name) => 'アカウントを作成しました！ようこそ、$nameさん';
  // 同期管理ウィジェット
  @override
  String get syncManagement => '同期管理';
  @override
  String get syncingFirestore => 'Firestoreから同期';
  @override
  String get clearCache => 'キャッシュクリア';
  @override
  String get clearCacheTitle => 'キャッシュクリア';
  @override
  String get clearCacheConfirm =>
      'ローカルキャッシュをクリアしますか？\n次回起動時にFirestoreから再取得されます。';
  @override
  String get clearCacheSuccess => 'キャッシュをクリアしました';
  @override
  String get debugLabel => 'デバッグ用';
  @override
  String get onlineStatus => 'オンライン状態';
  @override
  String get connected => '接続中';
  @override
  String get offline => 'オフライン';
  @override
  String get localModeNoSync => 'ローカルモード（同期機能なし）';

  // 認証・アカウント（追加）
  @override
  String get appDescription => '家族やグループで買い物リストを共有できるアプリです。';
  @override
  String get mainFeatures => '主な機能:';
  @override
  String get featureGroupSharing => '• グループでの買い物リストの共有';
  @override
  String get featureRealtimeSync => '• リアルタイム同期';
  @override
  String get featureOfflineSupport => '• オフライン対応';
  @override
  String get featureMemberManagement => '• メンバー管理';
  @override
  String get accountNotFound => 'アカウントが見つかりません';
  @override
  String get createNew => '新規作成';
  @override
  String get signUpRequiredTitle => 'サインアップが必要です';
  @override
  String get signUpToUseAll => 'サインアップして全機能を利用';
  @override
  String get later => '後で';
  @override
  String get scanQRRequiresSignUp => 'QRコード（要サインアップ）';
  @override
  String get inviteRequiresSignUp => '招待（要サインアップ）';
  @override
  String get inviteMemberLabel => 'メンバー招待';
  @override
  String get groupListSharing => 'グループでのリスト共有';
  @override
  String get qrInviteFeature => 'QRコード招待機能';
  @override
  String get accountCreated => 'アカウントを作成しました';
  @override
  String get accountCreationFailed => 'アカウント作成に失敗しました';
  @override
  String accountNotFoundBody(String email) =>
      '$email のアカウントが見つかりません。\n新規アカウントを作成しますか？';

  // 招待・メンバー管理（追加）
  @override
  String get generateInviteCode => '新しい招待コードを生成';
  @override
  String get deleteInviteCode => '招待を削除';
  @override
  String get deleteInviteCodeConfirm => 'この招待コードを削除しますか？';
  @override
  String get inviteManagement => '招待管理';
  @override
  String get activeInviteCodes => '有効な招待コード';
  @override
  String get noActiveInvites => '有効な招待コードはありません';
  @override
  String get copy => 'コピー';
  @override
  String get selectFromPool => 'プールから選択';
  @override
  String get newMember => '新規メンバー';
  @override
  String get noMembersInPool => 'プールにメンバーがいません';
  @override
  String get promoteToAdmin => '管理者に昇格';
  @override
  String get demoteToMember => 'メンバーに降格';
  @override
  String get promote => '昇格';
  @override
  String get demote => '降格';
  @override
  String get invitationResults => '招待結果';
  @override
  String get errorDetails => 'エラー詳細:';
  @override
  String promotedToAdmin(String name) => '$name さんを管理者に昇格しました';
  @override
  String demotedToMember(String name) => '$name さんをメンバーに降格しました';
  @override
  String sendInvitationsCount(int count) => '招待を送信 ($count個)';

  // QR・スキャン（追加）
  @override
  String get qrCodeReader => 'QRコード読み取り';
  @override
  String get manualInput => '手動入力';
  @override
  String get enter8CharCode => '8桁の英数字を入力してください';
  @override
  String get invalidQRFormat => '無効なQRコード形式です';
  @override
  String get checkCameraPermission => 'カメラの権限を確認してください';
  @override
  String get individualGroupInvite => '個別グループ招待';
  @override
  String get individualGroupInviteDesc => 'このグループのみにアクセス可能';
  @override
  String get friendInvite => 'フレンド招待';
  @override
  String get friendInviteDesc => 'あなたのすべてのグループにアクセス可能';
  @override
  String get enterInviteCode => '招待コードを入力';
  @override
  String inviteCodeRecognized(String code) => '招待コード「$code」を認識しました';
  @override
  String inviteToGroup(String groupName) => '「$groupName」への招待';

  // 招待モニター（追加）
  @override
  String get checkingInvitations => '招待状況を確認中...';
  @override
  String get processAll => 'すべて処理';
  @override
  String get rejectInvitation => '招待を拒否';
  @override
  String get reject => '拒否';
  @override
  String get invitationStats => '招待統計';
  @override
  String get joinGroup => 'グループに参加';
  @override
  String get joinGroupQuestion => '以下のグループに参加しますか？';
  @override
  String get join => '参加する';
  @override
  String joinAsRole(String role) => '$role として参加';
  @override
  String approvedJoin(String name) => '$name の参加を承認しました';
  @override
  String rejectConfirm(String name) => '$name の参加を拒否しますか？';
  @override
  String rejectedInvite(String name) => '$name の招待を拒否しました';
  @override
  String alreadyJoinedGroup(String name) => 'すでに「$name」に参加しています';

  // エラー・通知履歴（追加）
  @override
  String get noErrorHistory => 'エラー履歴はありません';
  @override
  String get markReadAndClose => '既読にして閉じる';
  @override
  String get markedAsRead => '既読にしました';
  @override
  String get deleteReadErrors => '既読エラーを削除';
  @override
  String get deleteReadErrorsConfirm => '既読のエラーログをすべて削除しますか？\nこの操作は元に戻せません。';
  @override
  String get noReadNotifications => '既読通知はありません';
  @override
  String markedReadFailed(String e) => '既読にできませんでした: $e';
  @override
  String deletedErrorLogs(int count) => '$count件のエラーログを削除しました';
  @override
  String deleteErrorLogFailed(String e) => 'エラーログの削除に失敗しました: $e';
  @override
  String deletedReadNotifications(int count) => '$count件の既読通知を削除しました';

  // ニュース・フィードバック（追加）
  @override
  String get thankYou => 'ご協力ありがとうございます！';
  @override
  String get surveyAction => 'アンケートに答える';
  @override
  String get remindLater => '後でお願いします';
  @override
  String get premiumPlan => 'プレミアムプラン';
  @override
  String get remindTomorrow => '明日また通知します';
  @override
  String get cannotOpenLink => 'リンクを開けませんでした';
  @override
  String get invalidLink => 'リンクが無効です';
  @override
  String get thanks => 'ありがとうございます！';
  @override
  String cannotOpenForm(String e) => 'フォームを開けませんでした: $e';

  // プレミアム・広告（追加）
  @override
  String get trialStarted => '無料体験を開始しました';
  @override
  String get startTrial => '体験開始';
  @override
  String get resetToFree => '無料プランにリセットしました';
  @override
  String get selectPlan => '選択';
  @override
  String get upgradedToAnnualPlan => '年間プランにアップグレードしました！';
  @override
  String get upgradedTo3YearPlan => '3年プランにアップグレードしました！';
  @override
  String get groupManagement => 'グループ管理';
  @override
  String get noGroupData => 'グループデータがありません';
  @override
  String get featureInProgress => '機能準備中';
  @override
  String get addGroupInProgress => 'グループ追加機能は現在準備中です。';
  @override
  String get toPremium => 'プレミアムへ';
  @override
  String get premiumBenefits => '✨ プレミアム特典';
  @override
  String get benefitNoAds => '• 広告の完全非表示';
  @override
  String get benefitPremiumSupport => '• プレミアムサポート';
  @override
  String get benefitEarlyAccess => '• 新機能の優先アクセス';
  @override
  String get pricePlan => '料金プラン';
  @override
  String get userChangedDetected => 'ユーザー変更を検知';
  @override
  String get differentUserLoggedIn => '異なるユーザーでログインしました。';
  @override
  String userPrevious(String user) => '前回: $user';
  @override
  String userCurrent(String user) => '今回: $user';
  @override
  String get whatToDoWithOldData => '以前のデータをどうしますか？';
  @override
  String get dataMigrationDescription =>
      '• 引き継ぐ: 既存のグループとショッピングリストが新しいユーザーに移行されます\n• 消去: 新しいユーザー用に空の状態から開始します';
  @override
  String get clearData => '消去';
  @override
  String get keepData => '引き継ぐ';
  @override
  String get secretModeEnabled => 'シークレットモードが有効です';
  @override
  String get groupDataRequiresLogin => 'グループデータを表示するにはログインが必要です';
  @override
  String get newGroup => '新しいグループ';
  @override
  String signInToUseGroup(String groupName) =>
      '$groupName機能を使用するには、まずサインインしてください';
  @override
  String get noSharedList => 'リストがありません';
  @override
  String createNewSharedList(String listName) => '新しい$listNameを作成';
  @override
  String duplicateListNameAlert(String name) => '「$name」という名前のリストは既に存在します';
  @override
  String deleteListConfirm(String name) => '「$name」を削除しますか？';
  @override
  String get listCreateHint => '例: 週末の買い物';
  @override
  String get listChangeNotification => 'リスト変更通知';
  @override
  String get listChangeNotificationDesc => 'アイテムの追加・削除・購入完了を5分ごとに通知';
  @override
  String get listNotificationOn => 'リスト変更通知をオンにしました';
  @override
  String get listNotificationOff => 'リスト変更通知をオフにしました';
  @override
  String get viewNotificationHistory => '通知履歴を見る';
  @override
  String get listChangeNotificationSettings => 'リスト変更通知の設定';
  @override
  String get shoppingListMode => '買い物リスト';
  @override
  String get todoShareMode => 'TODO共有';
  @override
  String modeChanged(String modeName) => 'モードを「$modeName」に変更しました';
  @override
  String get userNameSetting => 'ユーザー名設定';
  @override
  String get userNameSettingDesc => 'アプリ内で表示されるユーザー名を設定してください';
  @override
  String get userNameLabel => 'ユーザー名';
  @override
  String get userNameHint => '表示名を入力してください';
  @override
  String get userNameRequired => 'ユーザー名を入力してください';
  @override
  String get userNameTooShort => 'ユーザー名は2文字以上で入力してください';
  @override
  String get userNameTooLong => 'ユーザー名は20文字以内で入力してください';
  @override
  String get saving => '保存中...';
  @override
  String get saveUserName => 'ユーザー名を保存';
  @override
  String get userNameSaved => 'ユーザー名を保存しました';
  @override
  String saveFailed(Object e) => '保存に失敗しました: $e';
  @override
  String get currentPrefix => '現在';
  @override
  String get newsPanelTitle => '📰 ニュース・お知らせ';
  @override
  String get newsCardTitle => 'ニュース';
  @override
  String get newsLoading => 'ニュースを読み込み中...';
  @override
  String get tipsLabel => 'Tips';
  @override
  String get tipTapTitle => '基本操作: タップ';
  @override
  String get tipTapBody => 'アイテムの購入状態切替、グループのカレント選択などメイン操作はタップで行えます。';
  @override
  String get tipDoubleTapTitle => '骸技: ダブルタップ';
  @override
  String get tipDoubleTapBody => 'アイテムの編集、メンバーのホワイトボード表示などはダブルタップで開きます。';
  @override
  String get tipLongPressTitle => '安全操作: 長押し';
  @override
  String get tipLongPressBody => 'アイテム削除、グループ退出といった破壊的な操作は長押しで安全に実行できます。';
  @override
  String get tipGroupScreenTitle => 'グループ画面';
  @override
  String get tipGroupScreenBody => 'グループをタップ→カレント選択、ダブルタップ→メンバー管理、長押し→削除/退出です。';
  @override
  String get tipMemberScreenTitle => 'メンバー一覧画面';
  @override
  String get tipMemberScreenBody =>
      'メンバータップ→ロール変更（オーナー）または情報表示、ダブルタップ→ホワイトボード、長押し→メンバーを削除（オーナー）。';

  // 同期状態アイコン
  @override
  String get syncStatusSynced => '同期完了';
  @override
  String get syncStatusSyncing => '同期中...';
  @override
  String get syncStatusOffline => '接続断';
  @override
  String get syncStatusNotLoggedIn => '未ログイン';
  @override
  String get networkOfflineStatus => 'ネットワーク障害';
  @override
  String get checkingConnectionStatus => '接続確認中...';
  @override
  String get notSignedIn => '未サインイン';

  // ヘルプダイアログ
  @override
  String get helpTitle => 'ヘルプ';
  @override
  String get helpBasicUsage => '基本的な使い方';
  @override
  String helpBasicUsagePoint(int n) {
    const points = [
      'グループを作成して、メンバーを招待できます',
      '共有リストを共有して、リアルタイムで同期します',
      'アイテムを追加・購入完了マークで管理できます',
    ];
    return n >= 1 && n <= points.length ? points[n - 1] : '';
  }

  @override
  String get helpGroupInvite => 'グループ招待';
  @override
  String helpGroupInvitePoint(int n) {
    const points = [
      'QRコードを表示してメンバーを招待',
      'QRコードをスキャンしてグループに参加',
      '招待は24時間有効、最大5名まで',
    ];
    return n >= 1 && n <= points.length ? points[n - 1] : '';
  }

  @override
  String get helpSyncIcons => '同期状態アイコン';
  @override
  String helpSyncIconPoint(int n) {
    const points = [
      '🟢 緑: 同期完了',
      '🟠 オレンジ: 同期中',
      '🔴 赤: 接続断',
      '⚪ グレー: 未ログイン',
    ];
    return n >= 1 && n <= points.length ? points[n - 1] : '';
  }

  @override
  String get legalTitle => '法的情報';
  @override
  String get versionInfoTitle => 'バージョン情報';
  @override
  String get versionLabel => 'バージョン';
  @override
  String get buildNumberLabel => 'ビルド番号';
  @override
  String get packageNameLabel => 'パッケージ名';
  @override
  String get appFooterSubtitle => '共有アプリ';

  // 招待受諾ウィジェット
  @override
  String get inviteAcceptTitle => '招待を受ける';
  @override
  String get inviteAcceptDesc =>
      'グループに招待されましたか？\nQRコードをスキャンするか、招待コードを入力してください。';
  @override
  String get invalidQRCodeMsg => '無効なQRコード形式です';
  @override
  String get cameraErrorPrefix => 'カメラエラー:';
  @override
  String get unknownGroup => '不明なグループ';
  @override
  String invitationPendingApproval(String groupName) =>
      '招待元（$groupName）の確認をお待ちください';

  // ホームページ
  @override
  String get privacyPoint1 => '最初に共有される情報は、ログイン情報と表示名のみです';
  @override
  String get privacyPoint2 => 'リストは、あなたが共有したユーザーとのみ共有されます';
  @override
  String get privacyPoint3 => 'グループに参加するユーザーも同じポリシーが適用されます';
  @override
  String get privacyPoint4 => 'アプリの利用にはFirebaseアカウントが必須です';
  @override
  String get forNewUsersDesc =>
      'メールアドレスとパスワードでアカウント作成・ログインができます。\n既にアカウントをお持ちの方は同じ情報でログインしてください。';
  @override
  String howToUsePoint(int n) {
    const points = [
      '画面下の「グループ」タブでグループを管理できます',
      'グループを選択するとリストが表示されます',
      'QRコードで家族や友達を招待できます',
      '「設定」タブでアプリの設定ができます',
    ];
    return n >= 1 && n <= points.length ? points[n - 1] : '';
  }

  // 認証エラー
  @override
  String get signUpFailed => 'アカウント作成に失敗しました';
  @override
  String get emailAlreadyInUse => 'このメールアドレスは既に使用されています';
  @override
  String get weakPassword => 'パスワードが弱すぎます';
  @override
  String get signInFailed => 'サインインに失敗しました';
  @override
  String get userNotFoundSignIn => 'ユーザーが見つかりません。アカウント作成が必要です';
  @override
  String get wrongEmailOrPassword => 'メールアドレスまたはパスワードが正しくありません';

  // 共有リスト
  @override
  String quantityDisplay(int quantity) => '数量: $quantity';
  @override
  String deadlineDisplay(String date) => '期限: $date';
  @override
  String intervalDisplay(int days) => '$days日ごと';
  @override
  String itemDeletedName(String name) => '「$name」を削除しました';
  @override
  String itemDeleteFailed(String e) => '削除に失敗しました: $e';
  @override
  String itemDeleteConfirm(String name) => '「$name」を削除しますか？';

  // アカウント削除
  @override
  String deleteAccountWarningBody(String listName) =>
      '⚠️ この操作は取り消せません\n\n以下のデータが完全に削除されます:\n• アカウント情報\n• 全ての$listName\n• 作成したグループ（オーナーの場合）\n• ホワイトボードデータ\n• 通知履歴\n\n本当に削除しますか？';
  @override
  String finalConfirmationBody(String email) =>
      'メールアドレス: $email\n\nこのアカウントを本当に削除しますか？\n\nこの操作は取り消せません。';
  @override
  String get deletionCompleteBody =>
      'アカウントとすべてのデータを削除しました。\n\nGo Shopをご利用いただきありがとうございました。';
  @override
  String deletionFailedBody(String e) =>
      'アカウント削除中にエラーが発生しました。\n\nエラー内容:\n$e\n\nお手数ですが、開発者にお問い合わせください。';

  // グループリスト
  @override
  String memberCount(int count) => 'メンバー: $count人';
  @override
  String ownerDisplay(String name) => 'オーナー: $name';
  @override
  String syncErrorMessage(String error) => '同期エラー: $error';

  // 言語設定パネル
  @override
  String get displayLanguageTitle => '表示言語 / Language';
  @override
  String get displayLanguageDesc => 'アプリの表示言語を選択します（再起動で完全反映）';
  @override
  String get languageJa => '日本語';
  @override
  String get languageChangedEn =>
      'Language changed to English. Restart for full effect.';
  @override
  String get languageChangedJa => '言語を日本語に変更しました。完全に反映するには再起動してください。';

  // QRスキャンオーバーレイ
  @override
  String get qrCodeHereOverlay => 'QRコードをここに';

  // アプリモード依存の表示名
  @override
  String sharedListNameForMode(bool isShopping) =>
      isShopping ? '買い物リスト' : 'タスクリスト';
  @override
  String groupNameForMode(bool isShopping) => isShopping ? 'グループ' : 'チーム';

  // アイテム編集モーダル
  @override
  String get itemNameHintMilk => '例: 牛乳';
  @override
  String get intervalNone => '0 (なし)';
  @override
  String intervalDaysSuffix(int days) => '$days日ごとに購入';

  // ホワイトボード設定パネル
  @override
  String get adPrivacyOptionsTitle => '広告のプライバシー設定';
  @override
  String get adPrivacyOptionsDesc =>
      'お住まいの国・地域の規制に基づき、広告のパーソナライズや個人データの利用について、同意の変更や拒否（オプトアウト）をいつでも行えます。';
  @override
  String get adPrivacyOptionsButton => 'プライバシーの選択を管理する';
  @override
  String get multiModeAdConsentRequired =>
      '広告の利用に同意いただけていないため、マルチモードに切り替えられません。広告への同意を行うとマルチモードを利用できます。';
  @override
  String get multiModeAdConsentRequiredWithPremium =>
      '広告の利用に同意いただけていないため、マルチモードに切り替えられません。広告への同意を行うか、Premiumプランに加入するとマルチモードを利用できます。';
  @override
  String get adConsentAgainButton => '広告への同意を行う';
  @override
  String get familyCouponTitle => '家族特典クーポン';
  @override
  String familyCouponSponsorDesc(int limit) =>
      'このクーポンを家族に伝えると、あなたのグループに参加している家族$limit人までが Premium と同じ機能（広告非表示を含む）を使えます。特典はあなたの Premium が有効な間だけ利用できます。';
  @override
  String get familyCouponCopy => 'コピー';
  @override
  String get familyCouponCopied => 'クーポンをコピーしました';
  @override
  String familyCouponMembers(int count, int limit) =>
      '特典を利用中の家族（$count/$limit人）';
  @override
  String get familyCouponNoMembers => 'まだ特典を利用している家族はいません';
  @override
  String get familyCouponRemove => '解除';
  @override
  String get familyCouponRemoveConfirmTitle => '家族特典を解除しますか？';
  @override
  String familyCouponRemoveConfirmBody(String name) =>
      '$name さんの家族特典を解除します。解除すると枠が1人分空きます。';
  @override
  String get familyCouponRemoved => '家族特典を解除しました';
  @override
  String get familyCouponRedeemDesc =>
      '家族が Premium を利用している場合、その家族から受け取ったクーポンを入力すると Premium と同じ機能を使えます。入力するには、その家族のグループに参加している必要があります。';
  @override
  String get familyCouponInputHint => 'クーポン（例: ABCD-EFGH）';
  @override
  String get familyCouponRedeemButton => '特典を受け取る';
  @override
  String familyCouponRedeemed(String name) =>
      '$name さんの家族特典を有効にしました';
  @override
  String familyBenefitActive(String name) =>
      '$name さんの家族特典で Premium と同じ機能を利用中です';
  @override
  String familyBenefitSuspended(String name) =>
      '$name さんの Premium が無効のため、家族特典は停止中です。$name さんの Premium が再開すると自動で再開します。';
  @override
  String get familyNameUnknown => 'ご家族';
  @override
  String familyCouponError(String reason) => switch (reason) {
      'invalid-code' => 'クーポンが正しくありません',
      'own-coupon' => '自分のクーポンは使えません',
      'not-family' => 'クーポンを発行した人のグループに参加していないため使えません',
      'sponsor-inactive' => 'クーポンを発行した人の Premium が有効ではありません',
      'limit-reached' => 'このクーポンの利用人数が上限に達しています',
      'already-member' => 'すでにこのクーポンの特典を利用中です',
      'other-benefit-active' => 'すでに別の家族特典を利用中です',
      'not-premium' => 'クーポンは Premium 利用中のみ発行できます',
      _ => 'クーポンの処理に失敗しました。時間をおいて再度お試しください',
    };
  @override
  String get whiteboardSettingsTitle => 'ホワイトボード設定';
  @override
  String get customColorSettingsTitle => 'カスタム色設定';
  @override
  String get customColorSettingsDesc => '基本4色（黒・赤・緑・黄）に加えて、2色を自由に設定できます';
  @override
  String colorSlot(int n) => '色$n: ';
  @override
  String get errorWithPrefix => 'エラー';

  // フィードバックセクション
  @override
  String get feedbackSectionTitle => 'フィードバック送信';
  @override
  String get feedbackSectionDesc => 'ご意見・ご感想をお聞かせください';
  @override
  String get feedbackSectionSubDesc => 'テスト版の改善にご協力いただきます。わずか1分程度です。';
  @override
  String get feedbackButton => 'アンケートに答える';
  @override
  String get feedbackThanks => 'ご協力ありがとうございます！';
  @override
  String get formOpenFailed => 'フォームを開くことができませんでした';

  // 設定ページ
  @override
  String get settingsPagePlaceholder => '設定ページ（仮）';
  @override
  String get goShopSettingsLabel => 'Go Shop 設定';
  @override
  String get checkingAuthStatus => '認証状態を確認中...';
  @override
  String get errorOccurredTitle => 'エラーが発生しました';

  // アプリモード切り替えパネル
  @override
  String get appModeTitle => 'アプリモード';
  @override
  String get appModeDesc => 'アプリの表示モードを切り替えます';

  // 認証状態ヘルパー
  @override
  String featureRequiresSignUp(String feature) => '$featureを利用するには';
  @override
  String get signUpRequiredMsg => 'サインアップが必要です';
  @override
  String get welcomeToGoShop => 'GoShoppingへようこそ！';
  @override
  String get welcomeSubtitle => '家族やグループでリストを共有して、\nより便利に管理しましょう';
  @override
  String get availableFeatures => '✨ 利用可能な機能';
  @override
  String personalListCreate(String listType) => '個人用$listType作成';
  @override
  String get signUpPromptBody => 'この機能を利用するには、アカウント作成が必要です。\n'
      'サインアップすると以下の機能が利用できます：\n\n'
      '• グループでのリスト共有\n'
      '• QRコードでの簡単招待\n'
      '• メンバー管理機能\n'
      '• バックアップとデータ同期';

  // 通知履歴ページ
  @override
  String get weeksAgo => '週前';
  @override
  String get monthsAgo => 'ヶ月前';
  @override
  String get yearsAgo => '年前';
  @override
  String get timeUnknown => '時刻不明';
  @override
  String get unread => '未読';
  @override
  String get tooltipMarkRead => '既読にする';
  @override
  String get tooltipDeleteRead => '既読通知を削除';
  @override
  String get tooltipReload => '再読み込み';
  @override
  String get firestoreIndexRequired => 'Firestoreインデックスが必要です';
  @override
  String get firestoreIndexDesc => 'Firebase Consoleで複合インデックスを作成してください';
  @override
  String get errorWithDetail => 'エラーが発生しました: ';

  // エラー履歴ページ
  @override
  String get unknownOperation => '不明な操作';
  @override
  String get noErrorDetailMsg => 'エラーの詳細なし';
  @override
  String get permissionErrorLabel => '権限エラー';
  @override
  String get networkErrorLabel => 'ネットワークエラー';
  @override
  String get syncErrorLabel => '同期エラー';
  @override
  String get validationErrorLabel => '入力エラー';
  @override
  String get operationErrorLabel => '操作エラー';
  @override
  String get unknownErrorLabel => '不明なエラー';
  @override
  String get operationLabel => '操作';
  @override
  String get messageLabel => 'メッセージ';
  @override
  String get occurredAtLabel => '発生時刻';
  @override
  String get contextLabel => 'コンテキスト';
  @override
  String get stackTraceLabel => 'スタックトレース:';

  // QRコード表示・スキャン画面
  @override
  String get qrScanInstruction => 'QRコードを枠内に合わせてください';
  @override
  String get qrManualInputHint =>
      'QRコードが見つからない場合は、右上のキーボードアイコンから招待コードを手動入力できます。';
  @override
  String get inviteGenFailed => '招待の生成に失敗しました: ';
  @override
  String get qrScanDialogTitle => 'QRコード招待';
  @override
  String get qrScanDialogContent => 'グループ招待QRコードをスキャンして\nグループに参加できます';
  @override
  String get qrScanButton => 'QRコードをスキャン';

  // グループ招待ページ
  @override
  String get inviteType => '招待タイプ';
  @override
  String get inviteByQRTitle => 'QRコードで招待';
  @override
  String get scanQRToJoinDesc => 'このQRコードをスキャンしてグループに参加';
  @override
  String maxInviteCount(int n) => '招待可能人数: $n人';
  @override
  String get howToInviteTitle => '招待の仕方';
  @override
  String get howToInviteDesc => '1. QRコードを相手にスキャンしてもらう\n'
      '2. 相手がアプリで承諾すると自動的にメンバーに追加されます\n'
      '4. 承諾通知を受け取ったらグループを確認してください';
  // QRスキャン画面追加
  @override
  String get checkingInviteCode => '招待コードを確認中...';
  @override
  String get tooltipManualInput => 'コード手動入力';

  @override
  String notifListCreated(String name, String list) => '$name が「$list」を作成しました';
  @override
  String notifListDeleted(String name, String list) => '$name が「$list」を削除しました';
  @override
  String notifRenamed(String name, String oldName, String newName) =>
      '$name が「$oldName」を「$newName」に変更しました';
  @override
  String notifMemberJoined(String name, String group) =>
      '$name さんが「$group」に参加しました';
  @override
  String notifMembershipApproved(String group) =>
      group.isNotEmpty ? '「$group」への参加が承認されました' : 'グループへの参加が承認されました';
  @override
  String notifGroupDeleted(String name, String group) =>
      '$name が「$group」を削除しました';
  @override
  String notifMemberLeft(String name, String group) =>
      '$name が「$group」から退出しました';
  @override
  String notifYouLeft(String group) => '「$group」から退出しました';

  @override
  String notifRemovedFromGroup(String group) => '「$group」のメンバーから削除されました';

  @override
  String notifMemberRemoved(String name, String group) =>
      '$name さんが「$group」のメンバーから削除されました';

  @override
  String removeMemberConfirm(String name) => '$name さんをグループから削除しますか？';

  @override
  String get removeMemberWarning =>
      'このメンバーはグループのリストやホワイトボードを見られなくなります。\n追加したアイテムはグループに残ります。\n再度参加するには、招待が必要です。';

  @override
  String get removeMemberFailed =>
      'メンバーを削除できませんでした。通信状態を確認して、もう一度お試しください。';

  @override
  String memberRemoved(String name) => '$name さんを削除しました';

  @override
  String notifItemAdded(String name, String item, String list) =>
      '$name が「$list」に「$item」を追加しました';
  @override
  String notifItemRemoved(String name, String item, String list) =>
      '$name が「$list」から「$item」を削除しました';
  @override
  String notifItemPurchased(String name, String item, String list) =>
      '$name が「$list」の「$item」を購入しました';
  @override
  String notifWhiteboardUpdated(String name) => '$name さんがホワイトボードを更新しました';
  @override
  String notifWhiteboardEditStarted(String name) =>
      '$name さんがホワイトボードの描画を開始しました';
  @override
  String notifWhiteboardEditEnded(String name) => '$name さんがホワイトボードの描画を終了しました';

  @override
  String get opSignIn => 'サインイン';
  @override
  String get opCreateAccount => 'アカウント作成';
  @override
  String get opSaveUserName => 'ユーザー名保存';
  @override
  String get opResetPassword => 'パスワードリセット';
  @override
  String get opSignUp => 'サインアップ処理';
  @override
  String get opAddMember => 'メンバー追加';
  @override
  String get opUpdateGroupName => 'グループ名更新';
  @override
  String get opSaveWhiteboard => 'ホワイトボード保存';
  @override
  String get opClearWhiteboard => 'ホワイトボード全消去';
  @override
  String get opUpdatePurchaseStatus => '購入状態更新';
  @override
  String get opPremiumPurchase => 'Premium購入';
  @override
  String get opRestorePurchases => '購入の復元';
  @override
  String get opUpdateGroupMember => 'グループメンバー更新';
  @override
  String get opSendNotification => '通知送信';
  @override
  String get opLoadUserName => 'ユーザー名読み込み';
  @override
  String get opUpdateAllGroupUserNames => '全グループユーザー名更新';
  @override
  String get opGetGroupUserName => 'グループユーザー名取得';
  @override
  String get opGetGroupMembers => 'グループメンバー取得';
  @override
  String get opSignOutClear => 'サインアウト時クリア';
  @override
  String get opGetFirestoreUserName => 'Firestoreユーザー名取得';
  @override
  String get opSaveFirestoreUserName => 'Firestoreユーザー名保存';
  @override
  String get opDeleteFirestoreUserName => 'Firestoreユーザー名削除';
  @override
  String get opCreateUserProfile => 'ユーザープロフィール作成';
  @override
  String get opSaveBillingType => '課金タイプ保存';
  @override
  String get opSearchInvitableGroups => '招待可能グループ検索';
  @override
  String get opSendInvite => '招待送信';
  @override
  String get opAcceptInvitation => '招待受諾';
  @override
  String get opSearchPendingInvitations => '未受諾招待検索';
  @override
  String get opRecordInvitation => '招待受諾記録';
  @override
  String get opGetPendingInvitations => '未処理招待取得';
  @override
  String get opMarkInvitationProcessed => '招待処理済みマーク';
  @override
  String get opDeleteInvitation => '受諾招待削除';
  @override
  String get opCreateQrInvite => 'QR招待作成';
  @override
  String get opDecodeQrCode => 'QRコードデコード';
  @override
  String get opGetQrInviteDetails => 'QR招待詳細取得';
  @override
  String get opAcceptQrInvite => 'QR招待受諾';
  @override
  String currentRoleLabel(String role) => '現在のロール: $role';
  @override
  String get promoteToManagerDesc => 'マネージャーに昇格すると、メンバー招待や\nリスト編集ができるようになります。';
  @override
  String get demoteToMemberDesc => 'メンバーに降格すると、管理操作の\n権限が取り消されます。';
  @override
  String get promoteToManager => 'マネージャーに昇格';
  @override
  String get demoteToMemberAction => 'メンバーに降格';
  @override
  String promotedToManager(String name) => '$name さんをマネージャーに昇格しました';
  @override
  String demotedToMemberMsg(String name) => '$name さんをメンバーに降格しました';
  @override
  String get doubleTapWhiteboardHint => 'ダブルタップでホワイトボードを表示';
  @override
  String get doubleTapToOpen => 'ダブルタップで開く';
  @override
  String get doubleTapToView => 'ダブルタップで確認';
  @override
  String memberAddedMsg(String name) => '$name を追加しました';
  @override
  String get memberAddFailed => '追加に失敗しました';
  @override
  String get createAccountFailed => 'アカウント作成に失敗しました';
  @override
  String groupNameChangedMsg(String name) => 'グループ名を「$name」に変更しました';
  @override
  String get groupNameUpdateFailed => 'グループ名の更新に失敗しました';
  @override
  String get inviteFromPlusButton => '右上の + ボタンから\nメンバーを招待してください';
}
