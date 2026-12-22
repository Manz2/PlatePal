import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { after, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import {
  collection, collectionGroup, deleteDoc, deleteField, doc, getDoc, getDocs, orderBy, query,
  serverTimestamp, setDoc, setLogLevel, Timestamp, updateDoc,
} from 'firebase/firestore';

// Abgewiesene Zugriffe sind hier der Normalfall.
setLogLevel('silent');

const env = await initializeTestEnvironment({
  projectId: 'demo-platepal',
  firestore: { rules: readFileSync(new URL('../../../firestore.rules', import.meta.url), 'utf8') },
});
after(() => env.cleanup());

const UID = 'rules-owner';
const owner = env.authenticatedContext(UID).firestore();
const stranger = env.authenticatedContext('rules-stranger').firestore();
const anonymous = env.unauthenticatedContext().firestore();
const userPath = `users/${UID}`;
const created = Timestamp.fromMillis(1_700_000_000_000);
const picture = (id, uid = UID) => ({
  path: `users/${uid}/recipes/r1/${id}.jpg`, thumbPath: `users/${uid}/recipes/r1/${id}_thumb.jpg`,
});
const flour = { name: 'Mehl', quantity: 250.5, unit: 'g', rawAmount: '250,5 g' };
const recipe = {
  title: 'Pfannkuchen', description: '', servings: 4, totalMinutes: 30, ingredients: [flour], steps: ['Rühren'],
  diets: ['vegetarian'], cover: picture('cover'), attachments: [picture('a')], isFavorite: false,
  sourceUrl: 'https://example.com/', createdAt: created, updatedAt: serverTimestamp(), schemaVersion: 1,
};
const profile = { displayName: 'Beispiel', photoPath: `${userPath}/profile/p.jpg`, updatedAt: serverTimestamp() };
const without = (data, key) => Object.fromEntries(Object.entries(data).filter(([name]) => name !== key));
const seed = (path, data) => env.withSecurityRulesDisabled((context) => setDoc(doc(context.firestore(), path), data));
const recipeRef = (id, db = owner) => doc(db, userPath, 'recipes', id);

test('nur der Eigentümer liest, schreibt und löscht Rezepte', async () => {
  await assertSucceeds(setDoc(recipeRef('own'), recipe));
  await assertSucceeds(getDoc(recipeRef('own')));
  await assertSucceeds(getDocs(query(collection(owner, userPath, 'recipes'), orderBy('createdAt', 'desc'))));
  for (const db of [stranger, anonymous]) {
    await assertFails(getDoc(recipeRef('own', db)));
    await assertFails(getDocs(collection(db, userPath, 'recipes')));
    await assertFails(setDoc(recipeRef('own', db), recipe));
    await assertFails(setDoc(recipeRef('neu', db), recipe));
    await assertFails(updateDoc(recipeRef('own', db), { isFavorite: true, updatedAt: serverTimestamp() }));
    await assertFails(deleteDoc(recipeRef('own', db)));
  }
  await assertFails(getDocs(collectionGroup(owner, 'recipes')));
  await assertSucceeds(deleteDoc(recipeRef('own')));
});

test('nur der Eigentümer liest und schreibt das Profil, löschen darf es niemand', async () => {
  const ref = doc(owner, userPath);
  await assertSucceeds(setDoc(ref, profile));
  await assertSucceeds(setDoc(ref, { displayName: 'x', updatedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(ref, { photoPath: profile.photoPath, updatedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(ref, { photoPath: null, updatedAt: serverTimestamp() }));
  await assertSucceeds(getDoc(ref));
  await assertFails(deleteDoc(ref));
  await assertFails(getDocs(collection(owner, 'users')));
  for (const db of [stranger, anonymous]) {
    await assertFails(getDoc(doc(db, userPath)));
    await assertFails(setDoc(doc(db, userPath), profile));
    await assertFails(deleteDoc(doc(db, userPath)));
  }
});

test('Profil: Felder, Längen und Bildpfad', async () => {
  const ref = doc(owner, userPath);
  await assertSucceeds(setDoc(ref, { ...profile, displayName: 'ä'.repeat(60) }));
  for (const data of [
    without(profile, 'displayName'), without(profile, 'updatedAt'),
    { ...profile, displayName: '' }, { ...profile, displayName: 'x'.repeat(61) }, { ...profile, displayName: 5 },
    { ...profile, updatedAt: created }, { ...profile, updatedAt: 'heute' }, { ...profile, isAdmin: true },
    { ...profile, photoPath: 'users/rules-stranger/profile/p.jpg' }, { ...profile, photoPath: `${userPath}/recipes/r1/p.jpg` },
    { ...profile, photoPath: `${userPath}/profile/` }, { ...profile, photoPath: 'https://example.com/p.jpg' },
    { ...profile, photoPath: `x/${userPath}/profile/p.jpg` }, { ...profile, photoPath: 7 },
  ]) await assertFails(setDoc(ref, data));
});

test('Rezept: Grenzwerte sind erlaubt', async () => {
  for (const [index, data] of [
    recipe,
    without(without(without(without(recipe, 'servings'), 'totalMinutes'), 'cover'), 'sourceUrl'),
    { ...recipe, servings: null, totalMinutes: null, cover: null, sourceUrl: null, ingredients: [], steps: [], diets: [], attachments: [] },
    { ...recipe, title: 'x'.repeat(200), description: 'ß'.repeat(2000), servings: 99, isFavorite: true },
    { ...recipe, ingredients: Array(200).fill(flour), steps: Array(200).fill('Rühren'), diets: ['vegan', 'vegetarian', 'glutenFree'] },
    { ...recipe, attachments: Array.from({ length: 8 }, (_, i) => picture(i)) },
    // Die Regeln zählen UTF-16-Einheiten, ein Emoji also mindestens doppelt. Die App begrenzt genauso.
    { ...recipe, title: '🍲'.repeat(100), sourceUrl: 'x'.repeat(2000) },
  ].entries()) await assertSucceeds(setDoc(recipeRef(`gut-${index}`), data));
});

test('Rezept: ein vollständig gefülltes Rezept bleibt unter der Grenze von 1.000 Ausdrücken', async () => {
  const id = 'x'.repeat(100);
  const full = {
    ...recipe, title: 'x'.repeat(200), description: 'x'.repeat(2000), sourceUrl: 'x'.repeat(2000), servings: 99, totalMinutes: 100000,
    ingredients: Array(200).fill(flour), steps: Array(200).fill('Rühren'.repeat(50)), diets: ['vegan', 'vegetarian', 'glutenFree'],
    attachments: Array.from({ length: 8 }, (_, i) => picture(`${id}${i}`)), isFavorite: true,
  };
  await assertSucceeds(setDoc(recipeRef('voll'), full));
  await assertSucceeds(updateDoc(recipeRef('voll'), { attachments: full.attachments.toReversed(), updatedAt: serverTimestamp() }));
});

test('Rezept: jedes Pflichtfeld ist nötig, auch beim Ändern', async () => {
  await seed(`${userPath}/recipes/pflicht`, { ...recipe, updatedAt: created });
  for (const key of ['title', 'description', 'ingredients', 'steps', 'diets', 'attachments', 'isFavorite', 'createdAt', 'updatedAt', 'schemaVersion']) {
    await assertFails(setDoc(recipeRef('ohne'), without(recipe, key)));
    await assertFails(updateDoc(recipeRef('pflicht'), { updatedAt: serverTimestamp(), [key]: deleteField() }));
  }
});

const badValues = {
  title: ['', 'x'.repeat(201), 5, null],
  description: ['x'.repeat(2001), null, 5],
  servings: [0, 100, -1, 1.5, '4'],
  totalMinutes: [-1, 1.5, '30', 100001],
  ingredients: ['Mehl', null, {}, Array(201).fill(flour)],
  steps: ['Rühren', null, Array(201).fill('x')],
  diets: ['vegan', ['keto'], ['vegan', 7], ['vegan', 'vegan', 'vegan', 'vegan'], null],
  isFavorite: ['ja', 1, null],
  sourceUrl: ['', 5, 'x'.repeat(2001)],
  createdAt: ['2026', 5, null],
  updatedAt: [created, null, 5],
  schemaVersion: [0, '1', 1.5, null],
  cover: [
    'x', {}, { path: picture('a').path }, { ...picture('a'), url: 'x' }, { ...picture('a'), path: 5 }, { ...picture('a'), thumbPath: null }, { ...picture('a'), path: '' },
    { ...picture('a'), path: `${picture('a').path}|${picture('a').path}` }, { ...picture('a'), path: `x/${picture('a').path}` }, picture('a', 'rules-stranger'),
    { ...picture('a'), thumbPath: picture('a', 'rules-stranger').thumbPath },
    { ...picture('a'), path: `${userPath}/imports/r1/a.jpg` }, { ...picture('a'), path: `${userPath}/recipes/a.jpg` },
    { ...picture('a'), path: `${userPath}/recipes/r1/x/a.jpg` }, { ...picture('a'), path: 'https://example.com/a.jpg' },
  ],
  attachments: [
    null, {}, ['x'], Array(9).fill(picture('a')), [picture('a', 'rules-stranger')],
    [...Array(7).fill(picture('a')), picture('a', 'rules-stranger')], [...Array(7).fill(picture('a')), null],
  ],
  fremdesFeld: [true],
};

for (const [key, values] of Object.entries(badValues)) {
  test(`Rezept: ungültiges ${key} wird beim Anlegen und Ändern abgewiesen`, async () => {
    const id = `schlecht-${key}`;
    await seed(`${userPath}/recipes/${id}`, { ...recipe, updatedAt: created });
    for (const value of values) {
      await assertFails(setDoc(recipeRef(`${id}-neu`), { ...recipe, [key]: value }));
      await assertFails(updateDoc(recipeRef(id), { updatedAt: serverTimestamp(), [key]: value }));
    }
  });
}

test('Ändern schreibt nur geänderte Felder und updatedAt, createdAt bleibt fest', async () => {
  const ref = recipeRef('aendern');
  await assertSucceeds(setDoc(ref, recipe));
  await assertSucceeds(updateDoc(ref, { title: 'Crêpes', updatedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(ref, { isFavorite: true, updatedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(ref, { cover: null, servings: null, updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(ref, { title: 'Ohne Zeitstempel' }));
  await assertFails(updateDoc(ref, { createdAt: serverTimestamp(), updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(ref, { createdAt: Timestamp.fromMillis(1), updatedAt: serverTimestamp() }));
  assert.equal((await getDoc(ref)).get('title'), 'Crêpes');
});

test('Wiederherstellen legt mit dem alten createdAt neu an', async () => {
  const ref = recipeRef('zurueck');
  await assertSucceeds(setDoc(ref, recipe));
  const before = (await getDoc(ref)).data();
  await assertSucceeds(deleteDoc(ref));
  await assertSucceeds(setDoc(ref, { ...before, updatedAt: serverTimestamp() }));
  assert.deepEqual((await getDoc(ref)).get('createdAt'), created);
});

test('aiUsage: Eigentümer liest, niemand schreibt', async () => {
  const path = `${userPath}/aiUsage/2026-12-06`;
  await seed(path, { count: 1, updatedAt: created });
  await assertSucceeds(getDoc(doc(owner, path)));
  await assertFails(getDoc(doc(stranger, path)));
  await assertFails(getDoc(doc(anonymous, path)));
  for (const db of [owner, stranger, anonymous]) {
    await assertFails(setDoc(doc(db, path), { count: 0, updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, path), { count: 0 }));
    await assertFails(deleteDoc(doc(db, path)));
    await assertFails(setDoc(doc(db, userPath, 'aiUsage/2026-12-07'), { count: 0 }));
  }
});

test('config/app ist für alle einzeln lesbar, sonst gesperrt', async () => {
  await seed('config/app', { minVersionIos: '3.0.0', minVersionAndroid: '3.0.0' });
  await seed('config/geheim', { x: 1 });
  for (const db of [owner, anonymous]) {
    await assertSucceeds(getDoc(doc(db, 'config/app')));
    await assertFails(getDocs(collection(db, 'config')));
    await assertFails(getDoc(doc(db, 'config/geheim')));
    await assertFails(setDoc(doc(db, 'config/app'), { minVersionIos: '9.9.9' }));
    await assertFails(deleteDoc(doc(db, 'config/app')));
  }
});

test('_rtdbMigration und unbekannte Pfade sind zu', async () => {
  for (const path of ['_rtdbMigration/x', `${userPath}/_rtdbMigration/x`, `${userPath}/sonst/x`, `${userPath}/recipes/r1/unter/x`, 'recipes/x']) {
    await assertFails(getDoc(doc(owner, path)));
    await assertFails(setDoc(doc(owner, path), { x: 1 }));
  }
});
