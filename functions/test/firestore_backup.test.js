"use strict";

const assert = require("node:assert/strict");
const test = require("node:test");
const {
  collectAllData,
  countBackup,
  restoreAll,
  restoreUser,
} = require("../firestore_backup");

class FakeTimestamp {
  constructor(seconds, nanoseconds) {
    this.seconds = seconds;
    this.nanoseconds = nanoseconds;
  }
}
const Timestamp = FakeTimestamp;

// パスをキーにした最小 Firestore フェイク
function makeFakeDb(seed = {}, { failOn } = {}) {
  const store = new Map(Object.entries(seed));
  return {
    store,
    collection: (path) => ({
      get: async () => {
        if (failOn && path.endsWith(failOn)) throw new Error("unavailable");
        const depth = path.split("/").length + 1;
        const docs = [...store.entries()]
          .filter(
            ([key]) =>
              key.startsWith(`${path}/`) && key.split("/").length === depth,
          )
          .map(([key, data]) => ({
            id: key.split("/").pop(),
            data: () => data,
          }));
        return { docs };
      },
    }),
    doc: (path) => ({
      set: async (data) => {
        store.set(path, data);
      },
    }),
  };
}

const SEED = {
  "SharedGroups/g1": {
    ownerUid: "owner1",
    activeKeyVersion: 2,
    createdAt: new Timestamp(100, 5),
  },
  "SharedGroups/g1/sharedLists/l1": {
    listName: "list",
    items: { i1: { name: "encrypted", registeredDate: new Timestamp(200, 0) } },
  },
  "SharedGroups/g1/keyExchangeEvents/owner1": {
    encryptedGroupKey: "wrapped",
    keyVersion: 2,
  },
  "SharedGroups/g1/whiteboards/w1": { ownerId: "owner1" },
  "SharedGroups/g1/whiteboards/w1/strokes/s1": {
    points: [{ x: 1.5, y: 2 }],
    createdAt: new Timestamp(300, 0),
  },
  "SharedGroups/g2": { ownerUid: "owner2" },
  "SharedGroups/g2/sharedLists/l2": { listName: "other", items: {} },
  "notifications/n1": { read: false, timestamp: new Timestamp(400, 0) },
};

// 実際の保存と同じく JSON を経由させる
async function backup(seed = SEED) {
  const data = await collectAllData({ db: makeFakeDb(seed), Timestamp });
  return JSON.parse(JSON.stringify(data));
}

test("全データをバックアップして空のDBへ戻すと元と一致する", async () => {
  const db = makeFakeDb();
  const result = await restoreAll({
    db,
    Timestamp,
    backupData: await backup(),
    dryRun: false,
  });

  assert.deepEqual(Object.fromEntries(db.store), SEED);
  assert.equal(result.restoredGroups, 2);
  assert.equal(result.restoredNotifications, 1);
});

test("件数にサブコレクションが含まれる", async () => {
  assert.deepEqual(countBackup(await backup()), {
    groups: 2,
    sharedLists: 2,
    keyExchangeEvents: 1,
    whiteboards: 1,
    strokes: 1,
    notifications: 1,
  });
});

test("サブコレクションの読み取りに失敗したらバックアップも失敗する", async () => {
  for (const failOn of ["/sharedLists", "/whiteboards", "/strokes"]) {
    await assert.rejects(
      collectAllData({ db: makeFakeDb(SEED, { failOn }), Timestamp }),
      /unavailable/,
    );
  }
});

test("ユーザー復元は自分がオーナーのグループだけを書き込む", async () => {
  const db = makeFakeDb();
  const result = await restoreUser({
    db,
    Timestamp,
    backupData: await backup(),
    ownerUid: "owner1",
    dryRun: false,
  });

  assert.equal(result.restored, 1);
  assert.equal(result.skipped, 1);
  assert.ok(db.store.has("SharedGroups/g1/whiteboards/w1/strokes/s1"));
  assert.ok(![...db.store.keys()].some((k) => k.startsWith("SharedGroups/g2")));
  assert.ok(!db.store.has("notifications/n1"));
});

test("dryRun では何も書き込まない", async () => {
  const db = makeFakeDb();
  const backupData = await backup();
  await restoreUser({
    db,
    Timestamp,
    backupData,
    ownerUid: "owner1",
    dryRun: true,
  });
  await restoreAll({ db, Timestamp, backupData, dryRun: true });
  assert.equal(db.store.size, 0);
});

test("旧形式のバックアップは sharedLists と items の Map に復元する", async () => {
  const db = makeFakeDb();
  await restoreAll({
    db,
    Timestamp,
    dryRun: false,
    backupData: {
      collections: {
        SharedGroups: {
          g1: {
            ownerUid: "owner1",
            _subCollections: {
              SharedLists: {
                l1: {
                  listName: "old",
                  _subCollections: { items: { i1: { name: "a" } } },
                },
              },
              whiteboards: { w1: { ownerId: "owner1" } },
            },
          },
        },
      },
    },
  });

  assert.deepEqual(Object.fromEntries(db.store), {
    "SharedGroups/g1": { ownerUid: "owner1" },
    "SharedGroups/g1/sharedLists/l1": {
      listName: "old",
      items: { i1: { name: "a" } },
    },
    "SharedGroups/g1/whiteboards/w1": { ownerId: "owner1" },
  });
});
