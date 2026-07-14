import 'package:flutter/material.dart';
import 'package:nekogo/models/vocabulary.dart';
import 'package:nekogo/models/srs_record.dart';
import 'package:nekogo/models/kanji_srs_record.dart';
import 'package:nekogo/models/kenji.dart';
import 'package:nekogo/services/srs_service.dart';
import 'package:nekogo/services/tts_service.dart';

class RoundReviewState {
  final int repetitions;
  final double easinessFactor;
  final int intervalRounds;
  final int reviewInRound;

  RoundReviewState({
    required this.repetitions,
    required this.easinessFactor,
    required this.intervalRounds,
    required this.reviewInRound,
  });
}

RoundReviewState calculateSM2Rounds({
  required int quality,
  required int currentRepetitions,
  required double currentEF,
  required int currentIntervalRounds,
  required int currentRoundNumber,
}) {
  int nextRepetitions;
  double nextEF;
  int nextIntervalRounds;
  if (quality < 3) {
    nextRepetitions = 0;
    nextIntervalRounds = 1;
    nextEF = currentEF;
  } else {
    if (currentRepetitions == 0) {
      nextIntervalRounds = 1;
    } else if (currentRepetitions == 1) {
      nextIntervalRounds = 3;
    } else {
      nextIntervalRounds = (currentIntervalRounds * currentEF).round();
    }
    nextRepetitions = currentRepetitions + 1;
    nextEF = currentEF + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02));
  }

  if (nextEF < 1.3) nextEF = 1.3;

  int targetRound = currentRoundNumber + nextIntervalRounds;

  return RoundReviewState(
    repetitions: nextRepetitions,
    easinessFactor: nextEF,
    intervalRounds: nextIntervalRounds,
    reviewInRound: targetRound,
  );
}

class SrsViewModel extends ChangeNotifier {
  final SrsService _srsService = SrsService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Vocabulary> _dueVocabs = [];
  List<Vocabulary> get dueVocabs => _dueVocabs;

  Map<String, SrsRecord> _records = {};
  Map<String, SrsRecord> get records => _records;

  int _currentRoundNumber = 0;

  Future<int> getLessonRound(int lessonIndex) =>
      _srsService.getLessonRound(lessonIndex);

  // ── Kanji SRS state ─────────────────────────────────────────────────────────

  List<Kenji> _dueKanjis = [];
  List<Kenji> get dueKanjis => _dueKanjis;

  Map<String, KanjiSrsRecord> _kanjiRecords = {};
  Map<String, KanjiSrsRecord> get kanjiRecords => _kanjiRecords;

  int _kanjiCurrentRound = 0;
  int get kanjiCurrentRound => _kanjiCurrentRound;

  Future<void> fetchAllRecords() async {
    _isLoading = true;
    notifyListeners();
    try {
      final srsRecordsList = await _srsService.getAllRecords();
      _records = {for (var r in srsRecordsList) r.word: r};
    } catch (e) {
      debugPrint("Error loading all SRS records: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllKanjiRecords() async {
    _isLoading = true;
    notifyListeners();
    try {
      final list = await _srsService.getAllKanjiRecords();
      _kanjiRecords = {for (var r in list) r.kanji: r};
    } catch (e) {
      debugPrint('Error loading all kanji SRS records: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  Future<void> loadDueItems(
    List<Vocabulary> lessonVocabs,
    int lessonIndex,
  ) async {
    if (lessonVocabs.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final srsRecordsList = await _srsService.getAllRecords();
      _records = {for (var r in srsRecordsList) r.word: r};

      int fetchedRound = await _srsService.getLessonRound(lessonIndex);
      _currentRoundNumber = fetchedRound + 1;
      await _srsService.updateLessonRound(lessonIndex, _currentRoundNumber);

      List<Vocabulary> dueList = [];
      List<Vocabulary> otherList = [];

      for (var vocab in lessonVocabs) {
        final record = _records[vocab.word];
        if (record == null ||
            record.lessonReviewInRound <= _currentRoundNumber) {
          dueList.add(vocab);
        } else {
          otherList.add(vocab);
        }
      }

      if (dueList.length >= 10) {
        _dueVocabs = dueList.take(10).toList();
      } else {
        otherList.sort((a, b) {
          final efA = _records[a.word]?.lessonEasinessFactor ?? 2.5;
          final efB = _records[b.word]?.lessonEasinessFactor ?? 2.5;
          return efA.compareTo(efB);
        });

        int needed = 10 - dueList.length;
        _dueVocabs = [...dueList, ...otherList.take(needed)];
      }

      _dueVocabs.shuffle();
    } catch (e) {
      debugPrint("Error loading SRS records: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDueItemsByDate(List<Vocabulary> allVocabs) async {
    if (allVocabs.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final srsRecordsList = await _srsService.getAllRecords();
      _records = {for (var r in srsRecordsList) r.word: r};

      final now = DateTime.now();

      _dueVocabs = allVocabs.where((v) {
        final record = _records[v.word];
        if (record == null) {
          return true; // Not learned yet
        }
        return record.nextReview.isBefore(now) ||
            record.nextReview.isAtSameMomentAs(now);
      }).toList();

      _dueVocabs.shuffle();
      if (_dueVocabs.length > 20) {
        _dueVocabs = _dueVocabs.sublist(0, 20); // Limit session
      }
    } catch (e) {
      debugPrint("Error loading SRS records: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitGrade(
    Vocabulary vocab,
    int grade, {
    bool isClassicMode = true,
  }) async {
    var record = _records[vocab.word];

    // Classic fields
    int repetitions = record?.repetitions ?? 0;
    double easeFactor = record?.easeFactor ?? 2.5;
    int interval = record?.interval ?? 0;

    // Lesson round fields
    int lessonRepetitions = record?.lessonRepetitions ?? 0;
    double lessonEasinessFactor = record?.lessonEasinessFactor ?? 2.5;
    int lessonIntervalRounds = record?.lessonIntervalRounds ?? 0;
    int lessonReviewInRound = record?.lessonReviewInRound ?? 0;

    // Classic SM-2 Algorithm Implementation
    DateTime nextReview = record?.nextReview ?? DateTime.now();

    if (isClassicMode) {
      if (grade >= 3) {
        if (repetitions == 0) {
          interval = 1;
        } else if (repetitions == 1) {
          interval = 6;
        } else {
          interval = (interval * easeFactor).round();
        }
        repetitions++;
      } else {
        repetitions = 0;
        interval = 1;
      }

      easeFactor =
          easeFactor + (0.1 - (5 - grade) * (0.08 + (5 - grade) * 0.02));
      if (easeFactor < 1.3) easeFactor = 1.3;

      nextReview = DateTime.now().add(Duration(days: interval));
    } else {
      final state = calculateSM2Rounds(
        quality: grade,
        currentRepetitions: lessonRepetitions,
        currentEF: lessonEasinessFactor,
        currentIntervalRounds: lessonIntervalRounds,
        currentRoundNumber: _currentRoundNumber,
      );
      lessonRepetitions = state.repetitions;
      lessonEasinessFactor = state.easinessFactor;
      lessonIntervalRounds = state.intervalRounds;
      lessonReviewInRound = state.reviewInRound;
    }

    final newRecord = SrsRecord(
      word: vocab.word,
      repetitions: repetitions,
      easeFactor: easeFactor,
      interval: interval,
      nextReview: nextReview,
      lessonRepetitions: lessonRepetitions,
      lessonEasinessFactor: lessonEasinessFactor,
      lessonIntervalRounds: lessonIntervalRounds,
      lessonReviewInRound: lessonReviewInRound,
    );

    _records[vocab.word] = newRecord;

    _dueVocabs.remove(vocab);
    if (_dueVocabs.isNotEmpty) {
      TtsService().speak(_dueVocabs.first.word);
    }

    notifyListeners();

    await _srsService.updateRecord(newRecord);
  }

  // ── Kanji SRS methods ────────────────────────────────────────────────────────

  static const int kanjiSessionSize = 40;

  Future<void> loadKanjiSession(List<Kenji> allKanjis) async {
    if (allKanjis.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final records = await _srsService.getAllKanjiRecords();
      _kanjiRecords = {for (var r in records) r.kanji: r};

      final fetched = await _srsService.getKanjiSessionRound();
      _kanjiCurrentRound = fetched + 1;
      await _srsService.updateKanjiSessionRound(_kanjiCurrentRound);

      // Due = never seen OR reviewInRound <= current round
      final List<Kenji> due = [];
      final List<Kenji> other = [];

      for (var k in allKanjis) {
        final rec = _kanjiRecords[k.kanji];
        if (rec == null || rec.reviewInRound <= _kanjiCurrentRound) {
          due.add(k);
        } else {
          other.add(k);
        }
      }

      if (due.length >= kanjiSessionSize) {
        _dueKanjis = due.take(kanjiSessionSize).toList();
      } else {
        // Fill remainder with kanji that have the lowest easiness factor
        other.sort((a, b) {
          final efA = _kanjiRecords[a.kanji]?.easinessFactor ?? 2.5;
          final efB = _kanjiRecords[b.kanji]?.easinessFactor ?? 2.5;
          return efA.compareTo(efB);
        });
        final needed = kanjiSessionSize - due.length;
        _dueKanjis = [...due, ...other.take(needed)];
      }

      _dueKanjis.shuffle();
    } catch (e) {
      debugPrint('Error loading kanji SRS session: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitKanjiGrade(Kenji kenji, int grade) async {
    final record = _kanjiRecords[kenji.kanji];

    final state = calculateSM2Rounds(
      quality: grade,
      currentRepetitions: record?.repetitions ?? 0,
      currentEF: record?.easinessFactor ?? 2.5,
      currentIntervalRounds: record?.intervalRounds ?? 0,
      currentRoundNumber: _kanjiCurrentRound,
    );

    final newRecord = KanjiSrsRecord(
      kanji: kenji.kanji,
      repetitions: state.repetitions,
      easinessFactor: state.easinessFactor,
      intervalRounds: state.intervalRounds,
      reviewInRound: state.reviewInRound,
    );

    _kanjiRecords[kenji.kanji] = newRecord;
    _dueKanjis.remove(kenji);

    notifyListeners();

    await _srsService.updateKanjiRecord(newRecord);
  }
}
