// Seeder konten Firestore JejakKarbon (Firebase Admin SDK).
//
// Mengisi koleksi emission_factors, challenges, badges, dan tips dari
// file JSON di folder ./data. Aman dijalankan berulang (id dokumen tetap).
//
// Cara pakai (lihat README.md bagian "Mengisi data awal"):
//   1. Firebase Console > Project settings > Service accounts >
//      Generate new private key -> simpan sebagai tool/seed/serviceAccountKey.json
//      (JANGAN di-commit; sudah ada di .gitignore)
//   2. cd tool/seed && npm install && npm run seed
import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import admin from 'firebase-admin';

const here = dirname(fileURLToPath(import.meta.url));
const keyPath = join(here, 'serviceAccountKey.json');

if (!existsSync(keyPath)) {
  console.error('serviceAccountKey.json tidak ditemukan di tool/seed/.');
  console.error('Unduh dari Firebase Console > Project settings > Service accounts.');
  process.exit(1);
}

admin.initializeApp({
  credential: admin.credential.cert(JSON.parse(readFileSync(keyPath, 'utf8'))),
});
const db = admin.firestore();

const dataDir = join(here, 'data');
for (const file of readdirSync(dataDir).filter((f) => f.endsWith('.json'))) {
  const collection = file.replace('.json', '');
  const docs = JSON.parse(readFileSync(join(dataDir, file), 'utf8'));
  const batch = db.batch();
  for (const [id, data] of Object.entries(docs)) {
    const payload = { ...data };
    if (collection === 'emission_factors') {
      payload.updatedAt = admin.firestore.FieldValue.serverTimestamp();
    }
    batch.set(db.collection(collection).doc(id), payload, { merge: true });
  }
  await batch.commit();
  console.log(`✔ ${collection}: ${Object.keys(docs).length} dokumen`);
}
console.log('Selesai.');
process.exit(0);
