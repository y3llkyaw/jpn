import 'dart:developer';

import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:nekogo/models/vocabulary.dart';
import 'package:nekogo/services/tts_service.dart';
import 'package:nekogo/services/vocab_services.dart';

class VocabViewmodel extends ChangeNotifier {
  final _noOfLesson = 25;
  final VocabServices _services = VocabServices();

  bool _loading = false;
  bool get loading => _loading;

  int _pageIndex = 0;
  int get pageIndex => _pageIndex;

  List<List<Vocabulary>> _vocabsBatch = [];
  List<List<Vocabulary>> get vocabsBatch => _vocabsBatch;

  List<Vocabulary>? _currentVocabs;
  List<Vocabulary>? get currentVocabs => _currentVocabs;

  List<Vocabulary>? _viewVocabs;
  List<Vocabulary>? get viewVocabs => _viewVocabs;

  final TtsService _ttsService = TtsService();
  TtsService get ttsService => _ttsService;

  bool _isSpeakExample = false;
  bool get isSpeakExample => _isSpeakExample;

  List<GlobalKey<FlipCardState>> _cardKeys = [];
  List<GlobalKey<FlipCardState>> get cardKeys => _cardKeys;

  Future<void> getAllLesson() async {
    try {
      _loading = true;
      for (int i = 0; i <= _noOfLesson; i++) {
        List<Vocabulary> vocabularies = await _services.getVocabByLesson(i + 1);
        _vocabsBatch.add(vocabularies);
      }
    } catch (e) {
      log(e.toString());
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void initCardKeys() {
    log("init cards keys");
    _cardKeys.clear();
    for (int i = 0; i < 10; i++) {
      _cardKeys.add(GlobalKey<FlipCardState>());
    }
    notifyListeners();
  }

  void toggleSpeakExample() {
    _isSpeakExample = !_isSpeakExample;
    notifyListeners();
  }

  double _speechRate = 0.5;
  double get speechRate => _speechRate;

  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate;
    await _ttsService.flutterTts.setSpeechRate(rate);
    notifyListeners();
  }

  void changePageIndex(int index) {
    _pageIndex = index;
    log("change Page Index $index");
    notifyListeners();
  }

  Future<void> updateVocab(Vocabulary vocab, int lessonNo) async {
    await _services.updateVocab(vocab, lessonNo);
  }

  void setCurrentVocab(int lessonNo) {
    log("Set current vocabs for lesson $lessonNo");
    initCardKeys();
    _viewVocabs = _vocabsBatch[lessonNo - 1].toList();
    _currentVocabs = _vocabsBatch[lessonNo - 1].toList();
    notifyListeners();
  }

  void resetVocabs() {
    _viewVocabs = _currentVocabs?.toList();
    notifyListeners();
  }

  void shuffle() {
    log("shuffling");
    _viewVocabs?.shuffle();
    notifyListeners();
  }
}
