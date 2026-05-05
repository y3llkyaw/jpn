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

  void test() {}
}
