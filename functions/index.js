"use strict";

const dotenv = require("dotenv");
dotenv.config({ path: ".env.production" });

const { onSchedule } = require("firebase-functions/v2/scheduler");
const {
  onCall,
  onRequest,
  HttpsError,
} = require("firebase-functions/v2/https");
const { onMessagePublished } = require("firebase-functions/v2/pubsub");
const { onDocumentWritten } = require("firebase-functions/v2/firestore");
const { defineString } = require("firebase-functions/params");
const { initializeApp } = require("firebase-admin/app");
const {
  FieldValue,
  getFirestore,
  Timestamp,
} = require("firebase-admin/firestore");
const { getStorage } = require("firebase-admin/storage");
const {
  EARLY_DOWNLOAD_BENEFIT_PRODUCT_ID,
  PREMIUM_PRODUCT_ID,
  PREMIUM_MONTHLY_IOS_ID,
  PREMIUM_ANNUAL_PRODUCT_ID,
  PREMIUM_ANNUAL_IOS_ID,
  ReceiptValidationError,
  acknowledgeGoogleProductPurchase,
  acknowledgeGooglePurchase,
  expireEarlyDownloadBenefits,
  persistVerifiedEntitlement,
  verifyApplePurchase,
  verifyGoogleOneTimePurchase,
  verifyGooglePurchase,
} = require("./receipt_verification");
const { handlePlayRtdn } = require("./play_rtdn");
const {
  AppleNotificationError,
  handleAppleNotification,
} = require("./apple_notifications");
const {
  FamilyCouponError,
  issueFamilyCoupon,
  redeemFamilyCoupon,
  removeFamilyMember,
  syncFamilyBenefitsOnUserWrite,
} = require("./family_coupon");
const {
  DevToolError,
  isDevProject,
  setDevPurchaseType,
} = require("./dev_tools");
const {
  collectAllData,
  countBackup,
  restoreAll,
  restoreUser,
} = require("./firestore_backup");

const SUPPORTED_PREMIUM_PRODUCT_IDS = new Set([
  PREMIUM_PRODUCT_ID,
  PREMIUM_MONTHLY_IOS_ID,
  PREMIUM_ANNUAL_PRODUCT_ID,
  PREMIUM_ANNUAL_IOS_ID,
]);

initializeApp();

const REGION = "asia-northeast1";
const BACKUP_PREFIX = "firestore-snapshots";
const RETENTION_DAYS = 5;
// ストロークを含む復元は既定の60秒に収まらないことがある
const RESTORE_OPTIONS = {
  region: REGION,
  timeoutSeconds: 540,
  memory: "512MiB",
};
const GOOGLE_PLAY_PACKAGE_NAME = process.env.GOOGLE_PLAY_PACKAGE_NAME;
const PLAY_RTDN_TOPIC = process.env.PLAY_RTDN_TOPIC || "play-rtdn";
const APPLE_BUNDLE_ID = process.env.APPLE_BUNDLE_ID;
const APPLE_APP_ID = process.env.APPLE_APP_ID;

// ─────────────────────────────────────────────────────────────────────────────
// 0. ストア購入検証（Callable）
//    ストア照会・署名検証に成功した場合のみAdmin SDKでPremium権限を付与する
// ─────────────────────────────────────────────────────────────────────────────
exports.verifyPurchase = onCall(
  {
    region: REGION,
    enforceAppCheck: true,
    timeoutSeconds: 60,
    memory: "256MiB",
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "認証が必要です");
    }

    const platform = request.data?.platform;
    const productId = request.data?.productId;
    const verificationData = request.data?.verificationData;
    // 早期ダウンロード特典は Google Play の1回限りのアイテムとしてのみ存在する。
    const isEarlyDownloadBenefit =
      productId === EARLY_DOWNLOAD_BENEFIT_PRODUCT_ID &&
      platform === "google_play";
    if (!isEarlyDownloadBenefit &&
      !SUPPORTED_PREMIUM_PRODUCT_IDS.has(productId)) {
      throw new HttpsError("invalid-argument", "未対応の商品IDです");
    }

    try {
      let verification;
      if (isEarlyDownloadBenefit) {
        verification = await verifyGoogleOneTimePurchase({
          packageName: GOOGLE_PLAY_PACKAGE_NAME,
          productId,
          purchaseToken: verificationData,
        });
      } else if (platform === "google_play") {
        verification = await verifyGooglePurchase({
          packageName: GOOGLE_PLAY_PACKAGE_NAME,
          productId,
          purchaseToken: verificationData,
        });
      } else if (platform === "app_store") {
        const appAppleIdValue = APPLE_APP_ID;
        const appAppleId = appAppleIdValue
          ? Number.parseInt(appAppleIdValue, 10)
          : undefined;
        verification = await verifyApplePurchase({
          bundleId: APPLE_BUNDLE_ID,
          appAppleId,
          productId,
          signedTransaction: verificationData,
        });
      } else {
        throw new ReceiptValidationError(
          "invalid-argument",
          "未対応のストアです",
        );
      }

      await persistVerifiedEntitlement({
        db: getFirestore(),
        uid: request.auth.uid,
        platform,
        productId,
        verification,
      });

      if (platform === "google_play" &&
        verification.needsAcknowledgement) {
        const acknowledge = isEarlyDownloadBenefit
          ? acknowledgeGoogleProductPurchase
          : acknowledgeGooglePurchase;
        await acknowledge({
          packageName: GOOGLE_PLAY_PACKAGE_NAME,
          productId,
          purchaseToken: verificationData,
        });
        verification.storeAcknowledged = true;
      }

      console.log(
        `Purchase verified: uid=${request.auth.uid.slice(0, 3)}***, ` +
        `platform=${platform}, product=${productId}`,
      );
      return {
        verified: true,
        purchaseType: verification.purchaseType || "subscribe",
        expiresAt: verification.expiresAt.toISOString(),
        storeAcknowledged: verification.storeAcknowledged,
      };
    } catch (error) {
      console.error("Purchase verification failed", {
        uid: `${request.auth.uid.slice(0, 3)}***`,
        platform,
        productId,
        error: error?.message,
      });
      if (error instanceof ReceiptValidationError) {
        throw new HttpsError(error.code, error.message);
      }
      throw new HttpsError(
        "unavailable",
        "ストアで購入を確認できませんでした。時間をおいて再度お試しください",
      );
    }
  },
);

// ─────────────────────────────────────────────────────────────────────────────
// 0.5 Google Play リアルタイム デベロッパー通知（RTDN）
//     Play Console の請求サービス設定で登録した Pub/Sub トピックを購読し、
//     更新・解約・保留・失効・返金を Firestore の権限へ反映する。
// ─────────────────────────────────────────────────────────────────────────────
exports.playRtdnHandler = onMessagePublished(
  {
    topic: PLAY_RTDN_TOPIC,
    region: REGION,
    timeoutSeconds: 60,
    memory: "256MiB",
    retry: true,
  },
  async (event) => {
    try {
      const result = await handlePlayRtdn({
        db: getFirestore(),
        message: event.data?.message,
        packageName: GOOGLE_PLAY_PACKAGE_NAME,
      });
      console.log("[play-rtdn] handled", result);
    } catch (error) {
      // ペイロード不正は再送しても直らないので ack して捨てる。
      if (error && error.name === "RtdnError") {
        console.error("[play-rtdn] permanent error, dropping message", {
          error: error.message,
        });
        return;
      }
      // ストア照会や Firestore の一時障害は例外を投げて Pub/Sub 再送に委ねる。
      console.error("[play-rtdn] transient error, will retry", {
        error: error?.message,
      });
      throw error;
    }
  },
);

// ─────────────────────────────────────────────────────────────────────────────
// 0.55 App Store Server Notifications V2
//      App Store Connect の「App情報」に本関数の URL を登録し、
//      更新・解約・失効・返金を Firestore の権限へ反映する。
// ─────────────────────────────────────────────────────────────────────────────
exports.appStoreNotifications = onRequest(
  {
    region: REGION,
    timeoutSeconds: 60,
    memory: "256MiB",
    // Apple からの通知は認証ヘッダーを持たないため公開する。
    // 正当性は signedPayload の署名検証（Apple ルート証明書）で担保する。
    invoker: "public",
  },
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).send("Method Not Allowed");
      return;
    }

    try {
      const appAppleId = APPLE_APP_ID
        ? Number.parseInt(APPLE_APP_ID, 10)
        : undefined;
      const result = await handleAppleNotification({
        db: getFirestore(),
        signedPayload: req.body?.signedPayload,
        bundleId: APPLE_BUNDLE_ID,
        appAppleId,
      });
      console.log("[apple-notify] handled", result);
      res.status(200).send("OK");
    } catch (error) {
      // 署名・ペイロード不正は再送しても直らないので 400 で拒否する。
      if (error instanceof AppleNotificationError) {
        console.error("[apple-notify] permanent error, rejecting", {
          error: error.message,
        });
        res.status(400).send("Bad Request");
        return;
      }
      // Firestore の一時障害などは 500 を返して Apple の再送に委ねる。
      console.error("[apple-notify] transient error, will retry", {
        error: error?.message,
      });
      res.status(500).send("Internal Server Error");
    }
  },
);

// ─────────────────────────────────────────────────────────────────────────────
// 0.6 早期ダウンロード特典の失効
//     毎日 JST 03:00 に、引き換えから1年を過ぎた特典を free に戻す
// ─────────────────────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────
// 0-2. 家族特典クーポン（Callable + users トリガー）
//      Premium ユーザー固有のクーポンで、グループに参加している家族5人までを
//      Premium 同等（purchaseType: family）にする。詳細は family_coupon.js。
// ─────────────────────────────────────────────────────────────────────────────
const FAMILY_CALLABLE_OPTIONS = {
  region: REGION,
  enforceAppCheck: true,
  timeoutSeconds: 30,
  memory: "256MiB",
};

function toFamilyHttpsError(error) {
  if (error instanceof FamilyCouponError) {
    return new HttpsError(error.code, error.reason, { reason: error.reason });
  }
  console.error("[family-coupon] unexpected error", error);
  return new HttpsError("internal", "family-coupon-failed", {
    reason: "unknown",
  });
}

function requireAuthUid(request) {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "認証が必要です");
  }
  return request.auth.uid;
}

exports.issueFamilyCoupon = onCall(FAMILY_CALLABLE_OPTIONS, async (request) => {
  const uid = requireAuthUid(request);
  try {
    return await issueFamilyCoupon({ db: getFirestore(), uid });
  } catch (error) {
    throw toFamilyHttpsError(error);
  }
});

exports.redeemFamilyCoupon = onCall(FAMILY_CALLABLE_OPTIONS, async (request) => {
  const uid = requireAuthUid(request);
  try {
    return await redeemFamilyCoupon({
      db: getFirestore(),
      uid,
      code: request.data?.code,
    });
  } catch (error) {
    throw toFamilyHttpsError(error);
  }
});

exports.removeFamilyMember = onCall(FAMILY_CALLABLE_OPTIONS, async (request) => {
  const uid = requireAuthUid(request);
  try {
    await removeFamilyMember({
      db: getFirestore(),
      sponsorUid: uid,
      memberUid: request.data?.memberUid,
      deleteField: () => FieldValue.delete(),
    });
    return { removed: true };
  } catch (error) {
    throw toFamilyHttpsError(error);
  }
});

// Firestore のロケーションと同じリージョンで動かす
exports.syncFamilyBenefits = onDocumentWritten(
  { document: "users/{uid}", region: REGION },
  async (event) => {
    const before = event.data?.before?.exists ? event.data.before.data() : null;
    const after = event.data?.after?.exists ? event.data.after.data() : null;
    await syncFamilyBenefitsOnUserWrite({
      db: getFirestore(),
      uid: event.params.uid,
      before,
      after,
      deleteField: () => FieldValue.delete(),
    });
  },
);

// ─────────────────────────────────────────────────────────────────────────────
// 0-3. 開発用ツール（dev プロジェクトでのみ動く。本番では常に拒否）
//      ストアで購入せずに自分の purchaseType を subscribe / free に切り替える。
// ─────────────────────────────────────────────────────────────────────────────
exports.setDevPurchaseType = onCall(FAMILY_CALLABLE_OPTIONS, async (request) => {
  const uid = requireAuthUid(request);
  try {
    return await setDevPurchaseType({
      db: getFirestore(),
      uid,
      projectId: process.env.GCLOUD_PROJECT,
      purchaseType: request.data?.purchaseType,
    });
  } catch (error) {
    if (error instanceof DevToolError) {
      throw new HttpsError(error.code, error.message);
    }
    console.error("[dev-tools] unexpected error", error);
    throw new HttpsError("internal", "dev-tools-failed");
  }
});

exports.expireEarlyDownloadBenefits = onSchedule(
  {
    schedule: "0 3 * * *",
    timeZone: "Asia/Tokyo",
    region: REGION,
    timeoutSeconds: 120,
    memory: "256MiB",
  },
  async () => {
    const result = await expireEarlyDownloadBenefits({ db: getFirestore() });
    console.log("[early-download-benefit] expired", result);
  },
);

// ─────────────────────────────────────────────────────────────────────────────
// 1. スケジュールバックアップ
//    毎日 JST 00:00（= UTC 15:00）に実行
// ─────────────────────────────────────────────────────────────────────────────
exports.scheduledFirestoreBackup = onSchedule(
  {
    schedule: "0 15 * * *", // UTC 15:00 = JST 00:00
    timeZone: "UTC",
    region: REGION,
    timeoutSeconds: 540,
    memory: "512MiB",
  },
  async () => {
    // dev ではバックアップしない（バックアップ先の Storage を設定していない）
    if (isDevProject(process.env.GCLOUD_PROJECT)) {
      console.log("⏭️ dev プロジェクトのため Firestore バックアップをスキップします");
      return;
    }
    await runBackup();
  },
);

// ─────────────────────────────────────────────────────────────────────────────
// 2. バックアップ一覧取得（Callable）
// ─────────────────────────────────────────────────────────────────────────────
exports.listBackups = onCall({ region: REGION }, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "認証が必要です");
  }

  const bucket = getStorage().bucket();
  const [files] = await bucket.getFiles({ prefix: BACKUP_PREFIX });

  const backups = files
    .filter((f) => f.name.endsWith(".json"))
    .map((f) => ({
      fileName: f.name,
      date: (f.name.match(/(\d{4}-\d{2}-\d{2})/) || [])[1] || null,
      sizeBytes: parseInt(f.metadata.size || "0", 10),
      createdAt: f.metadata.timeCreated || null,
    }))
    .sort((a, b) => (b.date || "").localeCompare(a.date || ""));

  return { backups };
});

// ─────────────────────────────────────────────────────────────────────────────
// 3. ユーザーデータリストア（Callable）
//    呼び出し元の ownerUid に一致するグループのみリストア
//    dryRun: true にすると書き込みなしで件数だけ確認できる
// ─────────────────────────────────────────────────────────────────────────────
exports.restoreUserData = onCall(RESTORE_OPTIONS, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "認証が必要です");
  }

  const { backupFileName, dryRun = false } = request.data;
  if (!backupFileName) {
    throw new HttpsError("invalid-argument", "backupFileName は必須です");
  }

  const ownerUid = request.auth.uid;
  const backupData = await loadBackupFile(backupFileName);

  return await restoreUser({
    db: getFirestore(),
    Timestamp,
    backupData,
    ownerUid,
    dryRun,
  });
});

// ─────────────────────────────────────────────────────────────────────────────
// 4. 全データリストア（Callable・管理者のみ）
//    adminSecret（.env の ADMIN_RESTORE_SECRET と一致）が必要
// ─────────────────────────────────────────────────────────────────────────────
exports.restoreAllData = onCall(RESTORE_OPTIONS, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "認証が必要です");
  }

  const { backupFileName, adminSecret, dryRun = false } = request.data;

  const expectedSecret = process.env.ADMIN_RESTORE_SECRET;
  if (!expectedSecret || adminSecret !== expectedSecret) {
    throw new HttpsError("permission-denied", "管理者シークレットが不正です");
  }

  if (!backupFileName) {
    throw new HttpsError("invalid-argument", "backupFileName は必須です");
  }

  const backupData = await loadBackupFile(backupFileName);
  return await restoreAll({
    db: getFirestore(),
    Timestamp,
    backupData,
    dryRun,
  });
});

// ─────────────────────────────────────────────────────────────────────────────
// 内部ヘルパー
// ─────────────────────────────────────────────────────────────────────────────

/** バックアップ実体 */
async function runBackup() {
  const dateStr = new Date().toISOString().split("T")[0]; // YYYY-MM-DD
  const timestamp = new Date().toISOString().replace(/[:.]/g, "-");
  console.log(`🔒 Firestoreバックアップ開始: ${dateStr}`);

  const db = getFirestore();
  const bucket = getStorage().bucket();

  // データ収集
  const snapshot = await collectAllData({
    db,
    Timestamp,
    projectId: process.env.GCLOUD_PROJECT,
  });

  // GCS 保存
  const fileName = `${BACKUP_PREFIX}/${dateStr}/backup_${timestamp}.json`;
  const file = bucket.file(fileName);
  // ストロークの座標が多いため、整形せずに保存する
  await file.save(JSON.stringify(snapshot), {
    contentType: "application/json",
    metadata: { backupDate: dateStr, createdAt: new Date().toISOString() },
  });
  console.log(
    `✅ バックアップ保存: gs://${bucket.name}/${fileName}`,
    JSON.stringify(countBackup(snapshot)),
  );

  // 古いバックアップ削除（5日超）
  await deleteOldBackups(bucket);
}

/** 5日超のバックアップを GCS から削除 */
async function deleteOldBackups(bucket) {
  const [files] = await bucket.getFiles({ prefix: BACKUP_PREFIX });
  const cutoff = new Date();
  cutoff.setDate(cutoff.getDate() - RETENTION_DAYS);

  let deleted = 0;
  for (const file of files) {
    const match = file.name.match(/(\d{4}-\d{2}-\d{2})/);
    if (match && new Date(match[1]) < cutoff) {
      await file.delete();
      deleted++;
      console.log(`🗑️ 削除: ${file.name}`);
    }
  }
  console.log(`🧹 古いバックアップ削除完了: ${deleted}件`);
}

/** GCS からバックアップ JSON を読み込み */
async function loadBackupFile(fileName) {
  const bucket = getStorage().bucket();
  const file = bucket.file(fileName);
  const [exists] = await file.exists();
  if (!exists) {
    throw new HttpsError(
      "not-found",
      `バックアップファイルが見つかりません: ${fileName}`,
    );
  }
  const [content] = await file.download();
  return JSON.parse(content.toString("utf-8"));
}
