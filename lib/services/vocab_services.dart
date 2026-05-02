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

  void test() {}
}
