"use strict";

// Firestore バックアップの収集と復元。
//
// バックアップ JSON の形（_subCollections は Firestore のサブコレクション）:
//   collections.SharedGroups[groupId] = {
//     ...グループのフィールド,
//     _subCollections: {
//       sharedLists:       { [listId]: {...} },   // items はドキュメント内の Map
//       keyExchangeEvents: { [memberUid]: {...} },
//       whiteboards: {
//         [whiteboardId]: { ..., _subCollections: { strokes: {...} } },
//       },
//     },
//   }
//   collections.notifications[notificationId] = {...}
//
// keyExchangeEvents は、暗号化された商品名などを復元後に読むために必要。
// keyRecoveryEnvelopes は1日で失効する一時データなので対象にしない。

const BACKUP_FORMAT_VERSION = 2;
const READ_CONCURRENCY = 10;
const WRITE_CONCURRENCY = 50;

/** items を最大 limit 件ずつ並行に処理する。1件でも失敗したら全体を失敗させる。 */
async function forEachLimit(items, limit, task) {
  for (let i = 0; i < items.length; i += limit) {
    await Promise.all(items.slice(i, i + limit).map(task));
  }
}

// Firestore Timestamp ⇔ { __type: "Timestamp", seconds: N, nanoseconds: N }
function serializeDoc(data, Timestamp) {
  if (data === null || data === undefined) return data;
  if (data instanceof Timestamp) {
    return {
      __type: "Timestamp",
      seconds: data.seconds,
      nanoseconds: data.nanoseconds,
    };
  }
  if (Array.isArray(data)) return data.map((v) => serializeDoc(v, Timestamp));
  if (typeof data === "object") {
    return Object.fromEntries(
      Object.entries(data).map(([k, v]) => [k, serializeDoc(v, Timestamp)]),
    );
  }
  return data;
}

function deserializeDoc(data, Timestamp) {
  if (data === null || data === undefined) return data;
  if (Array.isArray(data)) return data.map((v) => deserializeDoc(v, Timestamp));
  if (typeof data === "object") {
    if (data.__type === "Timestamp" && "seconds" in data) {
      return new Timestamp(data.seconds, data.nanoseconds);
    }
    return Object.fromEntries(
      Object.entries(data).map(([k, v]) => [k, deserializeDoc(v, Timestamp)]),
    );
  }
  return data;
}

/**
 * SharedGroups（サブコレクションを含む）と notifications を収集する。
 * 読み取りに失敗したら例外を投げる。欠けたバックアップを成功扱いにしないため。
 */
async function collectAllData({ db, Timestamp, projectId, now = new Date() }) {
  const readCollection = async (path) => {
    const snap = await db.collection(path).get();
    return Object.fromEntries(
      snap.docs.map((doc) => [doc.id, serializeDoc(doc.data(), Timestamp)]),
    );
  };

  const groups = await readCollection("SharedGroups");
  await forEachLimit(Object.keys(groups), READ_CONCURRENCY, async (groupId) => {
    const base = `SharedGroups/${groupId}`;
    const [sharedLists, keyExchangeEvents, whiteboards] = await Promise.all([
      readCollection(`${base}/sharedLists`),
      readCollection(`${base}/keyExchangeEvents`),
      readCollection(`${base}/whiteboards`),
    ]);
    for (const [whiteboardId, whiteboard] of Object.entries(whiteboards)) {
      whiteboard._subCollections = {
        strokes: await readCollection(
          `${base}/whiteboards/${whiteboardId}/strokes`,
        ),
      };
    }
    groups[groupId]._subCollections = {
      sharedLists,
      keyExchangeEvents,
      whiteboards,
    };
  });

  return {
    formatVersion: BACKUP_FORMAT_VERSION,
    exportedAt: now.toISOString(),
    projectId: projectId || "unknown-project",
    collections: {
      SharedGroups: groups,
      notifications: await readCollection("notifications"),
    },
  };
}

/** ログ用の件数。中身は出さない。 */
function countBackup(backupData) {
  const counts = {
    groups: 0,
    sharedLists: 0,
    keyExchangeEvents: 0,
    whiteboards: 0,
    strokes: 0,
    notifications: Object.keys(backupData.collections?.notifications ?? {})
      .length,
  };
  for (const group of Object.values(
    backupData.collections?.SharedGroups ?? {},
  )) {
    const subs = group._subCollections ?? {};
    counts.groups++;
    counts.sharedLists += Object.keys(sharedListsOf(subs)).length;
    counts.keyExchangeEvents += Object.keys(subs.keyExchangeEvents ?? {})
      .length;
    for (const wb of Object.values(subs.whiteboards ?? {})) {
      counts.whiteboards++;
      counts.strokes += Object.keys(wb._subCollections?.strokes ?? {}).length;
    }
  }
  return counts;
}

/** 旧形式のバックアップはリストを "SharedLists" というキーで持つ。 */
function sharedListsOf(subCollections) {
  return { ...subCollections.SharedLists, ...subCollections.sharedLists };
}

/** グループ本体とサブコレクションを書き込む。バックアップにないドキュメントは消さない。 */
async function writeGroupData({ db, Timestamp, groupId, groupData }) {
  const base = `SharedGroups/${groupId}`;
  const { _subCollections: subs = {}, ...groupFields } = groupData;
  const writes = [];

  for (const [listId, listData] of Object.entries(sharedListsOf(subs))) {
    const { _subCollections: listSubs, ...listFields } = listData;
    // 旧形式の items サブコレクションは、アプリが読む Map フィールドへ移す
    const legacyItems = listSubs?.items ?? {};
    if (Object.keys(legacyItems).length > 0) {
      listFields.items = { ...legacyItems, ...listFields.items };
    }
    writes.push([`${base}/sharedLists/${listId}`, listFields]);
  }
  for (const [uid, event] of Object.entries(subs.keyExchangeEvents ?? {})) {
    writes.push([`${base}/keyExchangeEvents/${uid}`, event]);
  }
  for (const [wbId, wbData] of Object.entries(subs.whiteboards ?? {})) {
    const { _subCollections: wbSubs, ...wbFields } = wbData;
    writes.push([`${base}/whiteboards/${wbId}`, wbFields]);
    for (const [strokeId, stroke] of Object.entries(wbSubs?.strokes ?? {})) {
      writes.push([`${base}/whiteboards/${wbId}/strokes/${strokeId}`, stroke]);
    }
  }

  await db.doc(base).set(deserializeDoc(groupFields, Timestamp));
  await forEachLimit(writes, WRITE_CONCURRENCY, ([path, data]) =>
    db.doc(path).set(deserializeDoc(data, Timestamp)),
  );
}

/** 指定 ownerUid のグループだけリストア */
async function restoreUser({ db, Timestamp, backupData, ownerUid, dryRun }) {
  const groups = backupData.collections?.SharedGroups ?? {};
  let restored = 0;
  let skipped = 0;

  for (const [groupId, groupData] of Object.entries(groups)) {
    if (groupData.ownerUid !== ownerUid) {
      skipped++;
      continue;
    }
    if (!dryRun) await writeGroupData({ db, Timestamp, groupId, groupData });
    restored++;
  }

  return {
    success: true,
    dryRun,
    restored,
    skipped,
    message: dryRun
      ? `[DRY RUN] ${restored}件のグループをリストア予定（スキップ: ${skipped}件）`
      : `${restored}件のグループをリストアしました`,
  };
}

/** 全データリストア */
async function restoreAll({ db, Timestamp, backupData, dryRun }) {
  const groups = Object.entries(backupData.collections?.SharedGroups ?? {});
  const notifications = Object.entries(
    backupData.collections?.notifications ?? {},
  );

  if (!dryRun) {
    for (const [groupId, groupData] of groups) {
      await writeGroupData({ db, Timestamp, groupId, groupData });
    }
    await forEachLimit(notifications, WRITE_CONCURRENCY, ([docId, docData]) =>
      db.doc(`notifications/${docId}`).set(deserializeDoc(docData, Timestamp)),
    );
  }

  return {
    success: true,
    dryRun,
    restoredGroups: groups.length,
    restoredNotifications: notifications.length,
    message: dryRun
      ? `[DRY RUN] グループ${groups.length}件・通知${notifications.length}件をリストア予定`
      : `グループ${groups.length}件・通知${notifications.length}件をリストアしました`,
  };
}

module.exports = {
  collectAllData,
  countBackup,
  restoreAll,
  restoreUser,
};
