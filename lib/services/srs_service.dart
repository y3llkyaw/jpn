import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nekogo/models/srs_record.dart';
import 'package:nekogo/models/kanji_srs_record.dart';

class SrsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  Future<List<SrsRecord>> getAllRecords() async {
    if (_userId == null) return [];

    final query = await _db
        .collection('users')
        .doc(_userId)
        .collection('srs')
        .get();

    return query.docs.map((d) => SrsRecord.fromMap(d.data(), d.id)).toList();
  }

  Future<void> updateRecord(SrsRecord record) async {
    if (_userId == null) return;

    // We use the word as the Document ID since words are usually unique.
    // If a word contains a slash, Firestore will throw an error, but Japanese words do not.
    await _db
        .collection('users')
        .doc(_userId)
        .collection('srs')
        .doc(record.word)
        .set(record.toMap());
  }

  Future<int> getLessonRound(int lessonIndex) async {
    if (_userId == null) return 0;

    final doc = await _db
        .collection('users')
        .doc(_userId)
        .collection('lessonProgress')
        .doc(lessonIndex.toString())
        .get();

    return doc.data()?['currentRoundNumber'] ?? 0;
  }

  Future<void> updateLessonRound(int lessonIndex, int roundNumber) async {
    if (_userId == null) return;

    await _db
        .collection('users')
        .doc(_userId)
        .collection('lessonProgress')
        .doc(lessonIndex.toString())
        .set({'currentRoundNumber': roundNumber}, SetOptions(merge: true));
  }

  // ── Kanji SRS ──────────────────────────────────────────────────────────────

  Future<List<KanjiSrsRecord>> getAllKanjiRecords() async {
    if (_userId == null) return [];
    final query = await _db
        .collection('users')
        .doc(_userId)
        .collection('srs_kanji')
        .get();
    return query.docs
        .map((d) => KanjiSrsRecord.fromMap(d.data(), d.id))
        .toList();
  }

  Future<void> updateKanjiRecord(KanjiSrsRecord record) async {
    if (_userId == null) return;
    await _db
        .collection('users')
        .doc(_userId)
        .collection('srs_kanji')
        .doc(record.kanji)
        .set(record.toMap());
  }

  Future<int> getKanjiSessionRound() async {
    if (_userId == null) return 0;
    final doc = await _db
        .collection('users')
        .doc(_userId)
        .collection('kanjiSessionProgress')
        .doc('global')
        .get();
    return doc.data()?['currentRound'] ?? 0;
  }

  Future<void> updateKanjiSessionRound(int round) async {
    if (_userId == null) return;
    await _db
        .collection('users')
        .doc(_userId)
        .collection('kanjiSessionProgress')
        .doc('global')
        .set({'currentRound': round}, SetOptions(merge: true));
  }
}
