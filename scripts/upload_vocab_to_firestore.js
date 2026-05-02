#!/usr/bin/env node
/**
 * Uploads vocabulary_lesson.json to Firestore.
 *
 * Target structure:
 *   vocabulary (collection)
 *     lesson1 (document)
 *       vocabularies (subcollection)
 *         {auto-id} -> { word, kanji, romaji, meaning, imageUrl, example, type }
 *     lesson2 (document)
 *       vocabularies (subcollection)
 *         ...
 *
 * Auth: uses Firebase CLI refresh token (no service account needed).
 */

const fs = require('fs');
const path = require('path');
const https = require('https');
const os = require('os');

const PROJECT_ID = 'neko-go';
const VOCAB_JSON = path.join(__dirname, '../lib/data/vocabulary_lesson.json');

// ─────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────

function httpsRequest(options, body = null) {
  return new Promise((resolve, reject) => {
    const req = https.request(options, res => {
      let data = '';
      res.on('data', chunk => (data += chunk));
      res.on('end', () => {
        try {
          resolve({ status: res.statusCode, body: JSON.parse(data) });
        } catch {
          resolve({ status: res.statusCode, body: data });
        }
      });
    });
    req.on('error', reject);
    if (body) req.write(body);
    req.end();
  });
}

async function getAccessToken() {
  const configPath = path.join(os.homedir(), '.config', 'configstore', 'firebase-tools.json');
  const config = JSON.parse(fs.readFileSync(configPath, 'utf8'));
  const tokens = config?.tokens;
  if (!tokens) throw new Error('No tokens found. Run: firebase login');

  const now = Date.now();
  const expiresAt = tokens.expires_at || 0;

  // If access_token is still valid, use it directly
  if (tokens.access_token && expiresAt > now + 60000) {
    console.log('   Using cached access token (expires in', Math.round((expiresAt - now) / 60000), 'min)');
    return tokens.access_token;
  }

  throw new Error(
    'Firebase CLI access token expired. Please run any firebase CLI command (e.g. firebase projects:list) to refresh it, then retry.'
  );
}

// Convert a JS value to Firestore REST API format
function toFirestoreValue(value) {
  if (value === null || value === undefined) return { nullValue: null };
  if (typeof value === 'boolean') return { booleanValue: value };
  if (typeof value === 'number') {
    return Number.isInteger(value)
      ? { integerValue: String(value) }
      : { doubleValue: value };
  }
  if (typeof value === 'string') return { stringValue: value };
  if (Array.isArray(value)) {
    return { arrayValue: { values: value.map(toFirestoreValue) } };
  }
  if (typeof value === 'object') {
    const fields = {};
    for (const [k, v] of Object.entries(value)) {
      fields[k] = toFirestoreValue(v);
    }
    return { mapValue: { fields } };
  }
  return { stringValue: String(value) };
}

function toFirestoreDoc(obj) {
  const fields = {};
  for (const [k, v] of Object.entries(obj)) {
    fields[k] = toFirestoreValue(v);
  }
  return { fields };
}

// Firestore REST: create a document in a collection (auto-ID)
async function createDoc(accessToken, collectionPath, data) {
  const body = JSON.stringify(toFirestoreDoc(data));
  const res = await httpsRequest({
    hostname: 'firestore.googleapis.com',
    path: `/v1/projects/${PROJECT_ID}/databases/(default)/documents/${collectionPath}`,
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
      'Content-Length': Buffer.byteLength(body),
    },
  }, body);

  if (res.status >= 300) {
    throw new Error(`Firestore write error (${res.status}): ${JSON.stringify(res.body).slice(0, 300)}`);
  }
  return res.body;
}

// Firestore REST: create/overwrite a named document
async function setDoc(accessToken, docPath, data) {
  const body = JSON.stringify(toFirestoreDoc(data));
  const res = await httpsRequest({
    hostname: 'firestore.googleapis.com',
    path: `/v1/projects/${PROJECT_ID}/databases/(default)/documents/${docPath}`,
    method: 'PATCH',
    headers: {
      'Authorization': `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
      'Content-Length': Buffer.byteLength(body),
    },
  }, body);

  if (res.status >= 300) {
    throw new Error(`Firestore write error (${res.status}): ${JSON.stringify(res.body).slice(0, 300)}`);
  }
  return res.body;
}

// ─────────────────────────────────────────────────────────────────
// Main upload
// ─────────────────────────────────────────────────────────────────

async function main() {
  console.log('🔑 Getting access token...');
  const accessToken = await getAccessToken();
  console.log('✅ Authenticated\n');

  const rawData = JSON.parse(fs.readFileSync(VOCAB_JSON, 'utf8'));

  // Sort lessons: lesson_1, lesson_2 ... lesson_25
  const lessonKeys = Object.keys(rawData).sort((a, b) => {
    const na = parseInt(a.replace('lesson_', ''), 10);
    const nb = parseInt(b.replace('lesson_', ''), 10);
    return na - nb;
  });

  let totalUploaded = 0;

  for (const lessonKey of lessonKeys) {
    const lessonData = rawData[lessonKey];
    const lessonNumber = lessonData.lesson_number;
    const docName = `lesson${lessonNumber}`;
    const vocabArray = lessonData.vocabulary;

    // 1. Create/update the lesson document with metadata
    const lessonDocPath = `vocabulary/${docName}`;
    await setDoc(accessToken, lessonDocPath, {
      lessonNumber: lessonNumber,
      lessonName: docName,
    });

    console.log(`📚 Lesson ${lessonNumber} (${docName}): uploading ${vocabArray.length} vocab entries...`);

    // 2. Upload each vocab as a named document (vocab_0, vocab_1, ...) so
    //    re-running the script safely overwrites without creating duplicates.
    for (let i = 0; i < vocabArray.length; i++) {
      const vocab = { ...vocabArray[i], order: i };  // preserve JSON array order
      const docPath = `vocabulary/${docName}/vocabularies/vocab_${i}`;
      await setDoc(accessToken, docPath, vocab);
      process.stdout.write(`\r   ${i + 1}/${vocabArray.length}`);
    }
    console.log(`  ✅ Done`);
    totalUploaded += vocabArray.length;
  }

  console.log(`\n🎉 Upload complete! ${totalUploaded} vocab entries across ${lessonKeys.length} lessons.`);
}

main().catch(err => {
  console.error('\n❌ Error:', err.message);
  process.exit(1);
});
