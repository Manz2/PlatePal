import assert from 'node:assert/strict';
import { execFile } from 'node:child_process';
import { mkdtemp, readdir, readFile, rm, stat } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { after, before, test } from 'node:test';
import { fileURLToPath } from 'node:url';
import { deleteApp, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getDatabase } from 'firebase-admin/database';
import { getFirestore } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import sharp from 'sharp';

// Die Schritte bauen aufeinander auf: Trockenlauf, Umzug, Wiederholung, Änderungen in der neuen App.
const projectId = 'demo-platepal';
const local = /^(127\.0\.0\.1|localhost):\d+$/;
for (const service of ['FIREBASE_DATABASE', 'FIRESTORE', 'FIREBASE_STORAGE', 'FIREBASE_AUTH']) {
  assert.match(process.env[`${service}_EMULATOR_HOST`] ?? '', local, `${service}-Emulator fehlt`);
}
const script = fileURLToPath(new URL('../../lib/migration/migrate-rtdb-to-firestore.js', import.meta.url));
const app = initializeApp({
  projectId, databaseURL: `https://${projectId}.firebaseio.com`, storageBucket: `${projectId}.appspot.com`,
});
const database = getDatabase(app);
const firestore = getFirestore(app);
const bucket = getStorage(app).bucket();
const [anna, ben, gone, closed] = ['mig-anna', 'mig-ben', 'mig-geloescht', 'mig-ohne-auth'];
const soup = '-NjEtLV-------------';
const cake = '-NjEtLW-------------';
const hint = '-0-platepal-update';
let folder;

const url = (path, from = 'platepal-manz.appspot.com') =>
  `https://firebasestorage.googleapis.com/v0/b/${from}/o/${encodeURIComponent(path)}?alt=media&token=t`;
const legacy = (id, creator, changes = {}) => ({
  id, creator, isSubscription: false, privateRecipe: false, image: '', title: 'Suppe', description: 'Warm',
  guideText: ['Schneiden', 'Kochen'], ingredients: [{ name: 'Mehl', amount: '1 1/2 EL' }],
  vegetarisch: true, vegan: false, glutenfrei: false, ...changes,
});
const source = {
  [anna]: {
    name: 'Anna', image: `${anna}.png`, gruppe: { [ben]: true, [gone]: true },
    favoriten: { [soup]: anna, [cake]: ben, weg: ben },
    rezepte: {
      [soup]: legacy(soup, anna, { image: url('images/hoch.jpg'), attachments: [url('attachments/zettel.png')] }),
      kaputt: 'kein Rezept',
      halb: { title: 'Halb', guideText: { 0: 'a', 5: 'b' }, image: url('images/fehlt.jpg'), attachments: [url('attachments/defekt.jpg')] },
    },
  },
  [ben]: { name: 'Ben', rezepte: { [cake]: legacy(cake, ben, { title: 'Kuchen', image: url('images/quer.png') }) } },
  [gone]: { name: 'Weg', deleted: true, rezepte: { [soup]: legacy(soup, gone) } },
  [closed]: { name: 'Ohne Anmeldung', rezepte: { [soup]: legacy(soup, closed) } },
};

async function run(...args) {
  const report = join(folder, `bericht-${Math.random()}.json`);
  const result = await new Promise(resolve => {
    execFile(process.execPath, [script, '--project', projectId, '--report', report, ...args], { timeout: 60_000 },
      (error, stdout, stderr) => resolve({ code: error ? error.code : 0, stdout, stderr }));
  });
  const json = await readFile(report, 'utf8').then(JSON.parse, () => null);
  return { ...result, report: json, account: uid => json?.accounts.find(entry => entry.uid === uid) };
}
const write = (...args) => run('--write', '--backup-dir', join(folder, 'sicherung'), ...args);
const recipes = uid => firestore.collection(`users/${uid}/recipes`);
const legacyData = async () => (await database.ref('users').get()).val();

async function snapshot() {
  const documents = [];
  for (const uid of [anna, ben, gone, closed]) {
    const [profile, all] = await Promise.all([firestore.doc(`users/${uid}`).get(), recipes(uid).get()]);
    for (const entry of [profile, ...all.docs]) {
      if (entry.exists) documents.push([entry.ref.path, entry.updateTime.toMillis(), entry.data()]);
    }
  }
  const [files] = await bucket.getFiles();
  return { documents, files: files.map(file => [file.name, String(file.metadata.generation)]).sort() };
}

before(async () => {
  folder = await mkdtemp(join(tmpdir(), 'platepal-umzug-'));
  const image = (width, height) => sharp({ create: { width, height, channels: 3, background: '#c84' } });
  await Promise.all([
    bucket.file('images/hoch.jpg').save(await image(2400, 1200).jpeg().withMetadata({ orientation: 6 }).toBuffer()),
    bucket.file('images/quer.png').save(await image(500, 250).png().toBuffer()),
    bucket.file('attachments/zettel.png').save(await image(100, 100).png().toBuffer()),
    bucket.file('attachments/defekt.jpg').save(Buffer.from('kein Bild')),
    bucket.file(`userImages/${anna}.png`).save(await image(800, 800).png().toBuffer()),
    ...[anna, ben].map(uid => getAuth(app).createUser({ uid })),
    database.ref('users').set(source),
  ]);
});
after(async () => {
  await rm(folder, { recursive: true, force: true });
  await deleteApp(app);
});

test('Schreiben ohne Sicherung wird abgelehnt', async () => {
  const { code, report } = await run('--write');
  assert.equal(code, 2);
  assert.equal(report, null);
});

test('Trockenlauf schreibt nichts und sagt den Umzug voraus', async () => {
  const empty = await snapshot();
  const { code, report } = await run('--announce');
  assert.equal(code, 0);
  assert.deepEqual(await snapshot(), empty);
  assert.equal(empty.documents.length, 0);
  assert.equal((await firestore.collection('_rtdbMigration').get()).size, 0);
  assert.deepEqual(await legacyData(), source);
  assert.equal(report.totals.own.created, 3);
  assert.equal(report.totals.copies.created, 1);
  assert.equal(report.announced, 2);
});

test('Erster Lauf zieht Rezepte, Kopien, Favoriten und Bilder um', async () => {
  const { code, stdout, report, account } = await write();
  assert.equal(code, 0, stdout);
  assert.deepEqual(report.totals.check, { expected: 6, actual: 6 });

  const mapped = (await recipes(anna).doc(soup).get()).data();
  assert.equal(mapped.createdAt.toDate().toISOString(), '2023-11-14T22:13:20.000Z');
  assert.deepEqual(mapped.ingredients, [{ name: 'Mehl', quantity: 1.5, unit: 'EL', rawAmount: '1 1/2 EL' }]);
  assert.deepEqual(mapped.diets, ['vegetarian']);
  assert.equal(mapped.isFavorite, true);
  assert.equal(mapped.schemaVersion, 1);
  assert.match(mapped.cover.path, new RegExp(`^users/${anna}/recipes/${soup}/[0-9a-f]+\\.jpg$`));
  assert.equal(mapped.cover.thumbPath, mapped.cover.path.replace('.jpg', '_thumb.jpg'));
  for (const [path, width, height] of [[mapped.cover.path, 800, 1600], [mapped.cover.thumbPath, 200, 400]]) {
    const [content] = await bucket.file(path).download();
    const size = await sharp(content).metadata();
    assert.deepEqual([size.width, size.height, size.format], [width, height, 'jpeg']);
  }
  assert.equal(mapped.attachments.length, 1);
  assert.ok((await bucket.file('images/hoch.jpg').exists())[0], 'Original bleibt');

  const copy = (await recipes(anna).get()).docs.find(entry => entry.get('title') === 'Kuchen');
  assert.notEqual(copy.id, cake);
  assert.equal(copy.get('isFavorite'), true);
  assert.ok(copy.get('cover.path').startsWith(`users/${anna}/`));
  assert.equal((await recipes(ben).doc(cake).get()).get('isFavorite'), false);
  assert.equal((await recipes(ben).get()).size, 1);

  const half = (await recipes(anna).doc('halb').get()).data();
  assert.deepEqual([half.steps, half.cover, half.attachments], [['a', 'b'], null, []]);
  const profile = (await firestore.doc(`users/${anna}`).get()).data();
  assert.equal(profile.displayName, 'Anna');
  assert.equal((await sharp((await bucket.file(profile.photoPath).download())[0]).metadata()).width, 400);

  assert.equal((await recipes(gone).get()).size + (await recipes(closed).get()).size, 0);
  assert.equal(account(closed).status, 'noAuthUser');
  const codes = account(anna).issues.map(issue => issue.code);
  for (const code of ['recipeBroken', 'imageMissing', 'imageUnreadable', 'favoriteDangling', 'groupMemberDeleted']) {
    assert.ok(codes.includes(code), code);
  }
  assert.doesNotMatch(JSON.stringify(report), /Anna|Kuchen|Suppe/, 'Der Bericht nennt weder Namen noch Inhalte');

  assert.deepEqual(await legacyData(), source, 'Die alten Daten bleiben unverändert');
  const [backup] = await readdir(join(folder, 'sicherung'));
  assert.deepEqual(JSON.parse(await readFile(join(folder, 'sicherung', backup), 'utf8')).users, source);
  assert.equal((await stat(join(folder, 'sicherung', backup))).mode & 0o077, 0);
});

test('Zweiter Lauf ändert nichts', async () => {
  const first = await snapshot();
  const { code, report } = await write();
  assert.equal(code, 0);
  assert.deepEqual(await snapshot(), first);
  assert.equal(report.totals.own.unchanged, 3);
  assert.equal(report.totals.copies.unchanged, 1);
  assert.equal(report.totals.images.copied, 0);
});

test('In der neuen App Geändertes und Gelöschtes bleibt, nur Unberührtes wird nachgezogen', async () => {
  await recipes(anna).doc(soup).update({ title: 'Neue Suppe' });
  await recipes(ben).doc(cake).delete();
  await bucket.deleteFiles({ prefix: `users/${ben}/recipes/${cake}/` });
  await database.ref(`users/${anna}/rezepte/${soup}/title`).set('Alt geändert');
  await database.ref(`users/${ben}/rezepte/${cake}/title`).set('Kuchen 2');
  const { code, report, account } = await write();
  assert.equal(code, 0);
  assert.equal((await recipes(anna).doc(soup).get()).get('title'), 'Neue Suppe');
  assert.equal((await recipes(ben).doc(cake).get()).exists, false);
  assert.equal((await bucket.getFiles({ prefix: `users/${ben}/recipes/` }))[0].length, 0);
  assert.ok((await recipes(anna).get()).docs.some(entry => entry.get('title') === 'Kuchen 2'));
  assert.equal(account(anna).own.keptChanged, 1);
  assert.equal(account(ben).own.keptDeleted, 1);
  assert.deepEqual(report.totals.check, { expected: 6, actual: 6 });
});

test('Ein fremdes Dokument am Zielpfad ist eine Abweichung und wird nicht überschrieben', async () => {
  const id = 'neu-in-alt';
  await database.ref(`users/${ben}/rezepte/${id}`).set(legacy(id, ben));
  await recipes(ben).doc(id).set({ title: 'Schon da' });
  const { code, report } = await write('--uid', ben, '--announce');
  assert.equal(code, 1);
  assert.equal(report.accounts.length, 1);
  assert.equal(report.announced, null);
  assert.equal((await recipes(ben).doc(id).get()).get('title'), 'Schon da');
  assert.equal((await database.ref(`users/${ben}/rezepte/${hint}`).get()).exists(), false);
  await recipes(ben).doc(id).delete();
  await database.ref(`users/${ben}/rezepte/${id}`).remove();
});

test('Hinweis-Rezept steht nur in den alten Konten und nur einmal', async () => {
  const first = await write('--announce');
  assert.equal(first.code, 0, first.stdout);
  assert.equal(first.report.announced, 2);
  const users = await legacyData();
  // Alle Felder, die die alte App ohne Prüfung liest.
  const old = users[anna].rezepte[hint];
  assert.equal(old.title, 'Bitte PlatePal aktualisieren');
  assert.ok(Array.isArray(old.guideText) && Array.isArray(old.ingredients));
  for (const field of ['vegan', 'vegetarisch', 'glutenfrei', 'isSubscription', 'privateRecipe']) {
    assert.equal(typeof old[field], 'boolean');
  }
  assert.equal(users[gone].rezepte[hint], undefined);

  const second = await write('--announce');
  assert.equal(second.code, 0);
  assert.equal(second.report.announced, 0);
  for (const uid of [anna, ben]) {
    assert.ok((await recipes(uid).get()).docs.every(entry => !entry.get('title').includes('aktualisieren')));
  }
});
