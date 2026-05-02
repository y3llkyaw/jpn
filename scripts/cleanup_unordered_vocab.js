#!/usr/bin/env node
/**
 * Deletes vocab documents in Firestore that do NOT have an `order` field.
 *
 * Structure:
 *   vocabulary (collection)
 *     lesson1..lesson25 (documents)
 *       vocabularies (subcollection)
 *         - docs WITHOUT `order` field  → deleted
 *         - docs WITH `order` field     → kept
 */

const https = require('https');
const os = require('os');
const path = require('path');
const fs = require('fs');

const PROJECT_ID = 'neko-go';
const TOTAL_LESSONS = 25;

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

  throw new Error(
    'Firebase CLI access token expired. Run any firebase CLI command to refresh it, then retry.'
  );
}

// List all documents in a subcollection
async function listDocs(accessToken, collectionPath) {
  const res = await httpsRequest({
    hostname: 'firestore.googleapis.com',
    path: `/v1/projects/${PROJECT_ID}/databases/(default)/documents/${collectionPath}?pageSize=500`,
    method: 'GET',
    headers: { 'Authorization': `Bearer ${accessToken}` },
  });

  if (res.status >= 300) {
    throw new Error(`List error (${res.status}): ${JSON.stringify(res.body).slice(0, 200)}`);
  }
  return res.body.documents || [];
}

// Delete a document by its full resource name
async function deleteDoc(accessToken, docName) {
  // docName looks like: projects/neko-go/databases/(default)/documents/vocabulary/lesson1/vocabularies/abc123
  const pathPart = docName.replace(`projects/${PROJECT_ID}/databases/(default)/documents/`, '');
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

// Check if a Firestore document has an `order` field
function hasOrderField(doc) {
  return !!(doc.fields && doc.fields.order !== undefined);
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
    const toDelete = docs.filter(doc => !hasOrderField(doc));

    if (toDelete.length === 0) {
      console.log(`✅ Lesson ${lessonNum}: no unordered docs found`);
      continue;
    }

    console.log(`🗑️  Lesson ${lessonNum}: deleting ${toDelete.length} unordered doc(s)...`);
    for (const doc of toDelete) {
      await deleteDoc(accessToken, doc.name);
      process.stdout.write('.');
    }
    console.log(` done`);
    totalDeleted += toDelete.length;
  }

  console.log(`\n🎉 Cleanup complete! Deleted ${totalDeleted} unordered vocab document(s).`);
}

main().catch(err => {
  console.error('\n❌ Error:', err.message);
  process.exit(1);
});
