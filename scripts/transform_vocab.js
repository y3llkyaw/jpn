#!/usr/bin/env node
/**
 * Transforms vocabulary_lesson.json from old array-based structure to named fields.
 *
 * Old structure:
 *   { "key": "Myanmar meaning", "value": [word, kanji, romaji, imageUrl, example] }
 *
 * New structure:
 *   {
 *     "word": "...",
 *     "kanji": "...",
 *     "romaji": "...",
 *     "meaning": "...",   <- was "key"
 *     "imageUrl": "...",
 *     "example": "...",
 *     "type": "noun" | "verb1" | "verb2" | "verb3" | "adj1" | "adj2"
 *   }
 *
 * VocabType enum mapping:
 *   noun  -> nouns, pronouns, countries, fixed phrases, prefixes, suffixes, counters
 *   verb1 -> Group I verbs (u-verbs): ends in -う -く -ぐ -す -つ -ぬ -ぶ -む -る (non-ichidan)
 *   verb2 -> Group II verbs (ru-verbs / ichidan)
 *   verb3 -> Group III verbs: する、くる irregular
 *   adj1  -> い-adjectives
 *   adj2  -> な-adjectives
 */

const fs = require('fs');
const path = require('path');

const INPUT_PATH = path.join(__dirname, '../lib/data/vocabulary_lesson_backup.json');
const OUTPUT_PATH = path.join(__dirname, '../lib/data/vocabulary_lesson.json');

// ──────────────────────────────────────────────────────────────
// Heuristic type inference
// ──────────────────────────────────────────────────────────────

// Known verb3 words
const VERB3 = new Set(['します', 'する', 'きます', 'くる', 'きてください', 'してください']);

// Known い-adjectives stems (dictionary form ends in い but NOT な-adj)
const ADJ1_ENDINGS = ['い', 'おい', 'しい', 'ない', 'たい', 'らしい'];

// な-adjective markers in word/meaning
const ADJ2_MARKERS = ['[な]', 'な]', '[な', 'なadj'];

// Verb masu-form endings
const VERB_MASU = ['ます', 'ません', 'ました', 'ませんでした', 'まして'];

// Words that are counters / suffix / prefix patterns
const COUNTER_PREFIXES = ['～', '〜'];

function inferType(word, meaning, kanji) {
  const w = word.trim();
  const m = meaning.trim();

  // Check counters / suffix / prefix (starts with ～)
  if (COUNTER_PREFIXES.some(p => w.startsWith(p))) {
    return 'noun';
  }

  // な-adjective
  if (ADJ2_MARKERS.some(marker => w.includes(marker) || kanji.includes(marker) || m.includes('な形容詞'))) {
    return 'adj2';
  }

  // Verb forms: ends in ます、います、あります etc.
  const isVerb = VERB_MASU.some(ending => w.endsWith(ending));

  if (isVerb) {
    // Verb3 irregular
    if (VERB3.has(w) || w.includes('します') || w.includes('します') || w.includes('[します]') ||
        w.endsWith('します') || w.includes('きます')) {
      return 'verb3';
    }

    // Check for known verb2 (ru-verb) patterns
    // Stems: -e + ru  or  -i + ru patterns in masu form
    // Heuristic: if the romaji suggests -e or -i stem before "masu"
    // Many common verb2: います、みます、おきます、たべます、etc.
    const verb2Stems = [
      'います', 'みます', 'たべます', 'おきます', 'おります', 'でます', 'きます', 'ねます',
      'あびます', 'しらべます', 'こたえます', 'かんがえます', 'まちます', 'おしえます',
      'つかれます', 'おれます', 'きこえます', 'かかります', 'みせます', 'あつめます',
      'うまれます', 'ふえます', 'かえます', 'しめます', 'やめます', 'きめます',
      'しらべます', 'でかけます', 'おくれます', 'つかいます', 'あります',
    ];
    // Rough list of known verb1 (u-verb) masu forms
    const verb1Stems = [
      'あります', 'かいます', 'かきます', 'ききます', 'のみます', 'よみます', 'はなします',
      'まちます', 'いきます', 'かえります', 'はたらきます', 'やすみます', 'すわります',
      'とります', 'もちます', 'わかります', 'とまります', 'かかります', 'おくります',
      'あいます', 'まがります', 'いきます', 'つきます', 'のります', 'まわります',
      'はいります', 'とります', 'しります', 'なります', 'うります', 'ひきます',
      'うたいます', 'あそびます', 'よびます', 'すいます', 'おくります', 'だします',
      'もどります', 'かたります', 'こまります', 'たすかります', 'ふります',
      'すみます', 'あいます', 'てつだいます', 'はこびます', 'まもります',
      'かかります', 'かかります', 'きります', 'のぼります', 'わたります',
      'ならいます', 'ねがいます', 'もらいます',
    ];

    if (verb1Stems.includes(w)) return 'verb1';
    if (verb2Stems.includes(w)) return 'verb2';

    // Default: use romaji heuristic
    // verb2 (ichidan) romaji usually ends in 'masu' with -e or -i before it
    // e.g. tabemasu (tabe+masu), imasu (i+masu), okimasu (oki+masu)
    return 'verb1'; // fallback for verbs
  }

  // い-adjective: only classify as adj1 if the word has a known い-adj suffix.
  // Uses a strict SUFFIX whitelist to avoid misclassifying nouns like せんせい、がくせい.
  const ADJ1_KNOWN_SUFFIXES = [
    'しい', 'たい', 'らしい', 'づらい', 'にくい', 'やすい', 'おい',
    // Single-kanji i-adj stems (standalone common adjectives)
    'いい', 'よい',
  ];
  // Known stand-alone い-adjectives (exact match)
  const ADJ1_EXACT = new Set([
    'あおい', 'あかい', 'しろい', 'くろい', 'きいろい', 'ちゃいろい',
    'おおきい', 'ちいさい', 'たかい', 'やすい', 'ひくい', 'ながい', 'みじかい',
    'あたらしい', 'ふるい', 'いい', 'よい', 'わるい', 'おもしろい', 'つまらない',
    'おいしい', 'まずい', 'あつい', 'さむい', 'すずしい', 'あたたかい',
    'むずかしい', 'やさしい', 'いそがしい', 'たのしい', 'かなしい',
    'こわい', 'きたない', 'きれい', 'うつくしい', 'かっこいい', 'かわいい',
    'つよい', 'よわい', 'はやい', 'おそい', 'おおい', 'すくない',
    'とおい', 'ちかい', 'ひろい', 'せまい', 'かるい', 'おもい',
    'やわらかい', 'かたい', 'あまい', 'からい', 'すっぱい', 'にがい',
    'うるさい', 'しずかい', 'あかるい', 'くらい',
    'ほしい', 'かわいい', 'すごい', 'すばらしい',
  ]);
  if (ADJ1_EXACT.has(w) || ADJ1_KNOWN_SUFFIXES.some(s => w.endsWith(s) && w.length > s.length)) {
    return 'adj1';
  }

  // Default to noun
  return 'noun';
}

// ──────────────────────────────────────────────────────────────
// Main transform
// ──────────────────────────────────────────────────────────────

const raw = fs.readFileSync(INPUT_PATH, 'utf8');
const data = JSON.parse(raw);

// Deduplicate helper: track seen keys per lesson
function dedup(vocabArray) {
  const seen = new Set();
  return vocabArray.filter(item => {
    const sig = `${item.word}|${item.meaning}`;
    if (seen.has(sig)) return false;
    seen.add(sig);
    return true;
  });
}

const transformed = {};

for (const [lessonKey, lessonData] of Object.entries(data)) {
  const vocabList = lessonData.vocabulary.map(entry => {
    const meaning = (entry.key || '').trim();
    const valueArr = Array.isArray(entry.value) ? entry.value : [];

    const word    = (valueArr[0] || '').trim();
    const kanji   = (valueArr[1] || '').trim();
    const romaji  = (valueArr[2] || '').trim();
    const imageUrl = (valueArr[3] || '').trim();
    const example = (valueArr[4] || '').trim();

    const type = inferType(word, meaning, kanji);

    return { word, kanji, romaji, meaning, imageUrl, example, type };
  });

  transformed[lessonKey] = {
    lesson_number: lessonData.lesson_number,
    vocabulary: dedup(vocabList),
  };
}

fs.writeFileSync(OUTPUT_PATH, JSON.stringify(transformed, null, 2), 'utf8');
console.log('✅ Transformed and saved to:', OUTPUT_PATH);

// Print stats
let totalVocab = 0;
const typeCounts = { noun: 0, verb1: 0, verb2: 0, verb3: 0, adj1: 0, adj2: 0 };
for (const lesson of Object.values(transformed)) {
  for (const v of lesson.vocabulary) {
    totalVocab++;
    typeCounts[v.type] = (typeCounts[v.type] || 0) + 1;
  }
}
console.log(`\n📊 Stats: ${totalVocab} vocab entries`);
console.log('Type distribution:', typeCounts);
