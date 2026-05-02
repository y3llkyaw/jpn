import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:nekogo/models/vocabulary.dart';
import 'package:nekogo/services/vocab_services.dart';

class VocabViewmodel extends ChangeNotifier {
  final _noOfLesson = 25;
  final VocabServices _services = VocabServices();

  bool _loading = false;
  bool get loading => _loading;

  List<List<Vocabulary>> _vocabs = [];
  List<List<Vocabulary>> get vocabs => _vocabs;

  Future<void> getAllLesson() async {
    try {
      _loading = true;
      List<List<Vocabulary>> container = [];
      for (int i = 0; i <= _noOfLesson; i++) {
        List<Vocabulary> vocabularies = await _services.getVocabByLesson(i + 1);
        container.add(vocabularies);
      }
      _vocabs = container;
    } catch (e) {
      log(e.toString());
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
