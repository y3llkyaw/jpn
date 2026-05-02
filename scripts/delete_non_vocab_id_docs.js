#!/usr/bin/env node
/**
 * Deletes vocab documents in Firestore where the document ID
 * does NOT match the pattern: vocab_0, vocab_1, vocab_2, ...
 *
 * Structure:
 *   vocabulary (collection)
 *     lesson1..lesson25 (documents)
 *       vocabularies (subcollection)
 *         vocab_0, vocab_1, ...  ← KEPT
 *         <anything else>        ← DELETED
 */

const https = require('https');
const os = require('os');
const path = require('path');
const fs = require('fs');

const PROJECT_ID = 'neko-go';
const TOTAL_LESSONS = 25;

// Pattern: exactly "vocab_" followed by one or more digits
const VALID_ID = /^vocab_\d+$/;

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

  if (tokens.access_token && expiresAt > now + 60000) {
    console.log('   Using cached access token (expires in', Math.round((expiresAt - now) / 60000), 'min)');
    return tokens.access_token;
  }

  throw new Error('Firebase CLI access token expired. Run any firebase CLI command to refresh it.');
}

// List all documents in a subcollection (handles pagination)
async function listDocs(accessToken, collectionPath) {
  const all = [];
  let pageToken = null;

  do {
    const qs = `pageSize=300${pageToken ? `&pageToken=${pageToken}` : ''}`;
    const res = await httpsRequest({
      hostname: 'firestore.googleapis.com',
      path: `/v1/projects/${PROJECT_ID}/databases/(default)/documents/${collectionPath}?${qs}`,
      method: 'GET',
      headers: { 'Authorization': `Bearer ${accessToken}` },
    });

    if (res.status >= 300) {
      throw new Error(`List error (${res.status}): ${JSON.stringify(res.body).slice(0, 200)}`);
    }

    const docs = res.body.documents || [];
    all.push(...docs);
    pageToken = res.body.nextPageToken || null;
  } while (pageToken);

  return all;
}

// Delete a document by its full Firestore resource name
async function deleteDoc(accessToken, docResourceName) {
  const pathPart = docResourceName.replace(
    `projects/${PROJECT_ID}/databases/(default)/documents/`, ''
  );
  const res = await httpsRequest({
    hostname: 'firestore.googleapis.com',
    path: `/v1/projects/${PROJECT_ID}/databases/(default)/documents/${pathPart}`,
    method: 'DELETE',
    headers: { 'Authorization': `Bearer ${accessToken}` },
  });

  if (res.status >= 300) {
    throw new Error(`Delete error (${res.status}): ${JSON.stringify(res.body).slice(0, 200)}`);
  }
}

// Extract the bare document ID from a full resource name
function getDocId(docResourceName) {
  return docResourceName.split('/').pop();
}

// ─────────────────────────────────────────────────────────────────
// Main
// ─────────────────────────────────────────────────────────────────

async function main() {
  console.log('🔑 Getting access token...');
  const accessToken = await getAccessToken();
  console.log('✅ Authenticated\n');

  let totalDeleted = 0;

  for (let lessonNum = 1; lessonNum <= TOTAL_LESSONS; lessonNum++) {
    const docName = `lesson${lessonNum}`;
    const collectionPath = `vocabulary/${docName}/vocabularies`;

    const docs = await listDocs(accessToken, collectionPath);

    // Keep only docs whose ID does NOT match vocab_N
    const toDelete = docs.filter(doc => !VALID_ID.test(getDocId(doc.name)));

    if (toDelete.length === 0) {
      console.log(`✅ Lesson ${lessonNum}: all docs already have valid IDs`);
      continue;
    }

    console.log(`🗑️  Lesson ${lessonNum}: deleting ${toDelete.length} invalid doc(s)...`);
    for (const doc of toDelete) {
      const id = getDocId(doc.name);
      await deleteDoc(accessToken, doc.name);
      process.stdout.write(`   deleted: ${id}\n`);
    }
    console.log(`   ✅ Done`);
    totalDeleted += toDelete.length;
  }

  if (totalDeleted === 0) {
    console.log('\n🎉 Nothing to delete — all vocab docs already use vocab_N format!');
  } else {
    console.log(`\n🎉 Cleanup complete! Deleted ${totalDeleted} invalid doc(s).`);
  }
}

main().catch(err => {
  console.error('\n❌ Error:', err.message);
  process.exit(1);
});
