import assert from 'node:assert/strict';
import { after, test } from 'node:test';
import { deleteApp, initializeApp } from 'firebase-admin/app';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import { consumeDailyQuota } from '../../lib/ai/usage.js';

const app = initializeApp({ projectId: 'demo-platepal' }, 'usage');
after(() => deleteApp(app));
const firestore = getFirestore(app);

test('gleichzeitige Importe überschreiten das Tageslimit nicht', async () => {
  const uid = `limit-${Date.now()}`;
  const calls = Array.from({ length: 6 }, () => consumeDailyQuota(firestore, uid, new Date('2026-12-06T23:30:00Z'), 4));
  const results = await Promise.allSettled(calls);
  const rejected = results.filter(({ status }) => status === 'rejected');
  assert.equal(rejected.length, 2);
  for (const { reason } of rejected) {
    assert.equal(reason.code, 'resource-exhausted');
    assert.deepEqual(reason.details, { reason: 'quota' });
  }
  const usage = (await firestore.doc(`users/${uid}/aiUsage/2026-12-07`).get()).data();
  assert.equal(usage.count, 4);
  assert.ok(usage.updatedAt instanceof Timestamp);
});
