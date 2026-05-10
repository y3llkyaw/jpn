import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nekogo/models/vocabulary.dart';

class VocabServices {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<Vocabulary>> getVocabByLesson(int number) async {
    QuerySnapshot querySnapshot = await _db
        .collection('vocabulary')
        .doc('lesson$number')
        .collection('vocabularies')
        .orderBy('order')
        .get();

    return querySnapshot.docs
        .map((e) => Vocabulary.fromMap(e.data() as Map<String, dynamic>))
        .toList();
  }

  Future<void> updateVocab(Vocabulary vocab, int lessonNo) async {
    final QuerySnapshot querySnapshot = await _db
        .collection('vocabulary')
        .doc('lesson$lessonNo')
        .collection('vocabularies')
        .where('order', isEqualTo: vocab.id)
        .get();
    print(querySnapshot.docs.first.id);
    await _db
        .collection('vocabulary')
        .doc('lesson$lessonNo')
        .collection('vocabularies')
        .doc(querySnapshot.docs.first.id)
        .update(vocab.toMap());
  }

  /// Fetches ALL vocabularies across every lesson in a single Firestore request
  /// and returns them grouped by lesson as List<List<Vocabulary>>.
  /// Requires a Collection Group index on 'vocabularies' in the Firebase console.
  Future<List<List<Vocabulary>>> getAllVocabs() async {
    final QuerySnapshot snapshot = await _db
        .collectionGroup('vocabularies')
        .orderBy('order')
        .get();

    // Group docs by lesson number extracted from the path: vocabulary/lesson3/vocabularies/docId
    final Map<int, List<Vocabulary>> grouped = {};
    for (final doc in snapshot.docs) {
      final lessonId = doc.reference.parent.parent!.id; // e.g. "lesson3"
      final lessonNo = int.parse(lessonId.replaceAll('lesson', ''));
      final vocab = Vocabulary.fromMap(doc.data() as Map<String, dynamic>);
      grouped.putIfAbsent(lessonNo, () => []).add(vocab);
    }

    // Sort by lesson number and return as ordered list of lists
    final sortedKeys = grouped.keys.toList()..sort();
    return sortedKeys.map((key) => grouped[key]!).toList();
  }

  void test() {}
}
