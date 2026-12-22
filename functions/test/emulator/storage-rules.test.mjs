import { readFileSync } from 'node:fs';
import { after, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { deleteObject, getBytes, getMetadata, listAll, ref, updateMetadata, uploadBytes } from 'firebase/storage';

const env = await initializeTestEnvironment({
  projectId: 'demo-platepal',
  storage: { rules: readFileSync(new URL('../../../storage.rules', import.meta.url), 'utf8') },
});
after(() => env.cleanup());

const UID = 'storage-owner';
const owner = env.authenticatedContext(UID).storage();
const stranger = env.authenticatedContext('storage-stranger').storage();
const anonymous = env.unauthenticatedContext().storage();
const jpeg = { contentType: 'image/jpeg' };
const bytes = new Uint8Array([0xff, 0xd8, 0xff]);
const MAX = 10 * 1024 * 1024;

for (const path of ['recipes/r1/a.jpg', 'recipes/r1/a_thumb.jpg', 'profile/p.jpg', 'imports/i1/0.jpg']) {
  test(`nur der Eigentümer nutzt ${path}`, async () => {
    const full = `users/${UID}/${path}`;
    await assertSucceeds(uploadBytes(ref(owner, full), bytes, jpeg));
    await assertSucceeds(uploadBytes(ref(owner, full), bytes, jpeg));
    await assertSucceeds(getBytes(ref(owner, full)));
    for (const storage of [stranger, anonymous]) {
      await assertFails(getBytes(ref(storage, full)));
      await assertFails(getMetadata(ref(storage, full)));
      await assertFails(uploadBytes(ref(storage, full), bytes, jpeg));
      await assertFails(uploadBytes(ref(storage, `${full}.neu.jpg`), bytes, jpeg));
      await assertFails(deleteObject(ref(storage, full)));
    }
    await assertSucceeds(deleteObject(ref(owner, full)));
  });
}

test('nur JPEG, PNG und WebP', async () => {
  for (const contentType of ['image/jpeg', 'image/png', 'image/webp']) {
    await assertSucceeds(uploadBytes(ref(owner, `users/${UID}/recipes/typ/a.jpg`), bytes, { contentType }));
  }
  for (const contentType of ['image/svg+xml', 'image/gif', 'text/html', 'application/octet-stream', 'image/jpeg2']) {
    await assertFails(uploadBytes(ref(owner, `users/${UID}/recipes/typ/b.jpg`), bytes, { contentType }));
  }
  await assertFails(updateMetadata(ref(owner, `users/${UID}/recipes/typ/a.jpg`), { contentType: 'text/html' }));
});

test('leer und ab 10 MB ist Schluss', async () => {
  const target = ref(owner, `users/${UID}/recipes/gross/a.jpg`);
  await assertFails(uploadBytes(target, new Uint8Array(0), jpeg));
  await assertFails(uploadBytes(target, new Uint8Array(MAX), jpeg));
  await assertSucceeds(uploadBytes(target, new Uint8Array(MAX - 1), jpeg));
});

test('andere Pfade und Auflisten sind gesperrt', async () => {
  for (const path of ['alt.jpg', `users/${UID}/a.jpg`, `users/${UID}/recipes/a.jpg`, `users/${UID}/recipes/r1/tief/a.jpg`, `users/${UID}/profile/x/a.jpg`, `users/${UID}/anderes/r1/a.jpg`]) {
    await assertFails(uploadBytes(ref(owner, path), bytes, jpeg));
    await assertFails(getBytes(ref(owner, path)));
  }
  await assertFails(listAll(ref(owner, `users/${UID}/recipes`)));
  await assertFails(listAll(ref(owner, 'users')));
});
