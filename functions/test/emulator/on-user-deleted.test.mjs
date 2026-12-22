import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';
import { deleteApp, initializeApp } from 'firebase-admin/app';
import { getDatabase } from 'firebase-admin/database';
import { getFirestore } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { onUserDeleted } from '../../lib/users/onUserDeleted.js';

const app = initializeApp({
  projectId: 'demo-platepal',
  storageBucket: 'demo-platepal.appspot.com',
  databaseURL: `http://${process.env.FIREBASE_DATABASE_EMULATOR_HOST}?ns=demo-platepal`,
});
after(() => deleteApp(app));

const firestore = getFirestore();
const database = getDatabase();
const bucket = getStorage().bucket();
// „geloescht-2“ beginnt gleich: Der Präfix darf nicht zu viel treffen.
const GONE = 'geloescht';
const KEPT = 'geloescht-2';

before(async () => {
  for (const uid of [GONE, KEPT]) {
    const user = firestore.doc(`users/${uid}`);
    await user.set({ displayName: uid });
    await user.collection('recipes').doc('r1').set({ title: 'x' });
    await user.collection('aiUsage').doc('2026-12-06').set({ count: 1 });
    for (const path of ['recipes/r1/a.jpg', 'profile/p.jpg', 'imports/i/0.jpg']) await bucket.file(`users/${uid}/${path}`).save('x');
    await firestore.doc(`_rtdbMigration/${uid}`).set({ uid });
    await database.ref(`users/${uid}/rezepte/r1`).set({ title: 'alt' });
  }
});

async function traces(uid) {
  const user = firestore.doc(`users/${uid}`);
  const [files] = await bucket.getFiles({ prefix: `users/${uid}/` });
  return {
    profile: (await user.get()).exists,
    recipes: (await user.collection('recipes').get()).size,
    usage: (await user.collection('aiUsage').get()).size,
    marker: (await firestore.doc(`_rtdbMigration/${uid}`).get()).exists,
    files: files.length,
    legacy: (await database.ref(`users/${uid}`).once('value')).exists(),
  };
}

test('löscht alles vom Konto, nichts von anderen, und darf zweimal laufen', async () => {
  const everything = { profile: true, recipes: 1, usage: 1, marker: true, files: 3, legacy: true };
  assert.deepEqual(await traces(GONE), everything);
  await onUserDeleted.run({ uid: GONE }, {});
  await onUserDeleted.run({ uid: GONE }, {});
  assert.deepEqual(await traces(GONE), { profile: false, recipes: 0, usage: 0, marker: false, files: 0, legacy: false });
  assert.deepEqual(await traces(KEPT), everything);
});
