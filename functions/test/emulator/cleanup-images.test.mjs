import assert from 'node:assert/strict';
import { after, beforeEach, test } from 'node:test';
import { deleteApp, initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { runCleanup } from '../../lib/images/cleanupImages.js';

const app = initializeApp({ projectId: 'demo-platepal' }, 'cleanup');
after(() => deleteApp(app));

const firestore = getFirestore(app);
// Eigener Bucket: Die Function sieht alle Konten, andere Testdateien laufen parallel.
const bucket = getStorage(app).bucket('demo-platepal-cleanup');
const UID = 'aufraeumen';
const recipes = firestore.collection(`users/${UID}/recipes`);
const base = `users/${UID}/recipes/r1`;
const image = (id, folder = base) => ({ path: `${folder}/${id}.jpg`, thumbPath: `${folder}/${id}_thumb.jpg` });
const inDays = (days) => new Date(Date.now() + days * 24 * 60 * 60 * 1000 + 60_000);
// Kleine Seiten: Bild und Vorschau liegen so auch auf verschiedenen Seiten.
const run = (days) => runCleanup({ bucket, firestore, now: inDays(days), pageSize: 2 });
const upload = (...paths) => Promise.all(paths.map((path) => bucket.file(path).save('x', { contentType: 'image/jpeg' })));
const names = async () => (await bucket.getFiles())[0].map(({ name }) => name).sort();
const mark = async (path) => (await bucket.file(path).getMetadata())[0].metadata?.orphanedAt;

beforeEach(async () => {
  await bucket.deleteFiles({ force: true });
  await firestore.recursiveDelete(firestore.doc(`users/${UID}`));
});

test('verwendete Bilder bleiben: Titelbild, Anhang, anderes Rezept, Profil', async () => {
  const other = image('d', `users/${UID}/recipes/r2`);
  await recipes.doc('r1').set({ cover: image('a'), attachments: [image('b'), image('c'), other] });
  await firestore.doc(`users/${UID}`).set({ photoPath: `users/${UID}/profile/p.jpg` });
  const all = [image('a'), image('b'), image('c'), other].flatMap(Object.values).concat(`users/${UID}/profile/p.jpg`).sort();
  await upload(...all);
  for (const days of [8, 100]) assert.deepEqual(await run(days), { marked: 0, unmarked: 0, deleted: 0, importsDeleted: 0, failed: 0 });
  assert.deepEqual(await names(), all);
});

test('verwaiste Bilder: 7 Tage Ruhe, dann Marke, nach weiteren 30 Tagen gelöscht', async () => {
  await upload(...Object.values(image('a')), `users/${UID}/profile/alt.jpg`);
  assert.equal((await run(6)).marked, 0);
  assert.equal((await run(8)).marked, 3);
  const since = await mark(image('a').path);
  assert.equal(since, await mark(image('a').thumbPath));
  assert.deepEqual(await run(9), { marked: 0, unmarked: 0, deleted: 0, importsDeleted: 0, failed: 0 });
  assert.equal(await mark(image('a').path), since);
  assert.equal((await run(37)).deleted, 0);
  assert.equal((await run(39)).deleted, 3);
  assert.deepEqual(await names(), []);
});

test('wieder verwendete Bilder verlieren die Marke und die Frist beginnt neu', async () => {
  await upload(...Object.values(image('a')));
  await bucket.file(image('a').path).setMetadata({ metadata: { eigenes: 'bleibt' } });
  await run(8);
  await recipes.doc('r1').set({ cover: image('a'), attachments: [] });
  assert.equal((await run(39)).unmarked, 2);
  assert.equal(await mark(image('a').path), undefined);
  assert.equal((await bucket.file(image('a').path).getMetadata())[0].metadata.eigenes, 'bleibt');
  await recipes.doc('r1').delete();
  assert.equal((await run(40)).marked, 2);
  assert.equal((await run(60)).deleted, 0);
  assert.equal((await run(71)).deleted, 2);
});

test('Bild und Vorschau gehören zusammen', async () => {
  await upload(...Object.values(image('a')), ...Object.values(image('b')), `${base}/bz.jpg`);
  // Nur die Vorschau ist noch genannt: beide bleiben.
  await recipes.doc('r1').set({ cover: { thumbPath: image('a').thumbPath }, attachments: [] });
  // Nur das Bild ist markiert: die Vorschau übernimmt dessen Frist.
  const since = inDays(-20).toISOString();
  await bucket.file(image('b').path).setMetadata({ metadata: { orphanedAt: since } });
  assert.equal((await run(8)).marked, 2);
  assert.equal(await mark(image('b').thumbPath), since);
  assert.equal((await run(11)).deleted, 2);
  assert.deepEqual(await names(), [...Object.values(image('a')), `${base}/bz.jpg`].sort());
});

test('Importfotos gehen nach einem Tag, unbekannte Pfade bleiben', async () => {
  const photo = `users/${UID}/imports/i1/0.jpg`;
  const unknown = ['alt.jpg', `users/${UID}/sonst.jpg`, `users/${UID}/recipes/direkt.jpg`];
  await upload(photo, ...unknown);
  assert.equal((await run(0)).importsDeleted, 0);
  assert.equal((await run(1)).importsDeleted, 1);
  await run(100);
  assert.deepEqual(await names(), unknown.sort());
});

test('ein Konto ohne Dokumente verliert seine Bilder erst nach der Frist', async () => {
  const lost = image('x', 'users/verschwunden/recipes/r9');
  await upload(...Object.values(lost));
  assert.equal((await run(8)).marked, 2);
  assert.equal((await run(39)).deleted, 2);
});
