import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:nekogo/models/enums.dart';
import 'package:nekogo/models/vocabulary.dart';
import 'package:nekogo/services/tts_service.dart';
import 'package:nekogo/services/vocab_services.dart';

class VocabViewmodel extends ChangeNotifier {
  final VocabServices _services = VocabServices();

  bool _loading = false;
  bool get loading => _loading;

  bool _isFetching = false;

  int _pageIndex = 0;
  int get pageIndex => _pageIndex;

  List<List<Vocabulary>> _vocabsBatch = [];
  List<List<Vocabulary>> get vocabsBatch => _vocabsBatch;

  FilterType? _filterType;
  FilterType? get filterType => _filterType;

  List<Vocabulary>? _currentVocabs;
  List<Vocabulary>? get currentVocabs => _currentVocabs;

  List<Vocabulary>? _viewVocabs;
  List<Vocabulary>? get viewVocabs => _viewVocabs;

  final TtsService _ttsService = TtsService();
  TtsService get ttsService => _ttsService;

  bool _isSpeakExample = false;
  bool get isSpeakExample => _isSpeakExample;

  void changeFilterType(FilterType? value) {
    _filterType = value;
    _updateViewVocabsByFilter(value);
    notifyListeners();
  }

  void _updateViewVocabsByFilter(FilterType? value) {
    if (_currentVocabs == null) return;

    if (value == null) {
      _viewVocabs = _currentVocabs!.toList();
    } else if (value == FilterType.noun) {
      _viewVocabs = _currentVocabs!
          .where((e) => e.type == VocabType.noun)
          .toList();
    } else if (value == FilterType.verb) {
      _viewVocabs = _currentVocabs!
          .where(
            (e) =>
                e.type == VocabType.verb1 ||
                e.type == VocabType.verb2 ||
                e.type == VocabType.verb3,
          )
          .toList();
    } else if (value == FilterType.adji) {
      _viewVocabs = _currentVocabs!
          .where((e) => e.type == VocabType.adj1 || e.type == VocabType.adj2)
          .toList();
    }
  }

  Future<void> getAllLesson() async {
    if (_isFetching) return;
    try {
      _isFetching = true;
      _loading = true;

      log("Fetching all vocabs in one request...");
      _vocabsBatch = await _services.getAllVocabs();

      log("Fetched ${_vocabsBatch.length} lessons");
    } catch (e) {
      log(e.toString());
    } finally {
      _loading = false;
      _isFetching = false;
      notifyListeners();
    }
  }

  void toggleSpeakExample() {
    _isSpeakExample = !_isSpeakExample;
    notifyListeners();
  }

  double _speechRate = 0.5;
  double get speechRate => _speechRate;

  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate;
    await _ttsService.flutterTts.setLanguage('ja-JP');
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

    // Update the cached batch for this lesson
    final batchIndex = lessonNo - 1;
    if (batchIndex >= 0 && batchIndex < _vocabsBatch.length) {
      _vocabsBatch[batchIndex] = _vocabsBatch[batchIndex]
          .map((v) => v.id == vocab.id ? vocab : v)
          .toList();
    }

    // Update _currentVocabs and re-apply the current filter to _viewVocabs
    _currentVocabs = _currentVocabs
        ?.map((v) => v.id == vocab.id ? vocab : v)
        .toList();
    _updateViewVocabsByFilter(_filterType);

    notifyListeners();
  }

  void setCurrentVocab(int lessonNo) {
    log("Set current vocabs for lesson $lessonNo");
    _viewVocabs = _vocabsBatch[lessonNo - 1].toList();
    _currentVocabs = _vocabsBatch[lessonNo - 1].toList();
    notifyListeners();
  }

  void resetVocabs() {
    // _viewVocabs = _currentVocabs?.toList();
    _updateViewVocabsByFilter(_filterType);
    notifyListeners();
  }

  void shuffle() {
    log("shuffling");
    _viewVocabs?.shuffle();
    notifyListeners();
  }
}
