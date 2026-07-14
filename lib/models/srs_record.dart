import 'package:cloud_firestore/cloud_firestore.dart';

class SrsRecord {
  final String word;
  
  // Classic SRS fields
  final int repetitions;
  final double easeFactor;
  final int interval;
  final DateTime nextReview;

  // Lesson by Lesson round-based SRS fields
  final int lessonRepetitions;
  final double lessonEasinessFactor;
  final int lessonIntervalRounds;
  final int lessonReviewInRound;

  SrsRecord({
    required this.word,
    required this.repetitions,
    required this.easeFactor,
    required this.interval,
    required this.nextReview,
    this.lessonRepetitions = 0,
    this.lessonEasinessFactor = 2.5,
    this.lessonIntervalRounds = 0,
    this.lessonReviewInRound = 0,
  });

  factory SrsRecord.fromMap(Map<String, dynamic> map, String word) {
    return SrsRecord(
      word: word,
      repetitions: map['repetitions'] ?? 0,
      easeFactor: (map['easeFactor'] ?? 2.5).toDouble(),
      interval: map['interval'] ?? 0,
      nextReview: (map['nextReview'] as Timestamp).toDate(),
      lessonRepetitions: map['lessonRepetitions'] ?? 0,
      lessonEasinessFactor: (map['lessonEasinessFactor'] ?? 2.5).toDouble(),
      lessonIntervalRounds: map['lessonIntervalRounds'] ?? 0,
      lessonReviewInRound: map['lessonReviewInRound'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'repetitions': repetitions,
      'easeFactor': easeFactor,
      'interval': interval,
      'nextReview': Timestamp.fromDate(nextReview),
      'lessonRepetitions': lessonRepetitions,
      'lessonEasinessFactor': lessonEasinessFactor,
      'lessonIntervalRounds': lessonIntervalRounds,
      'lessonReviewInRound': lessonReviewInRound,
    };
  }
}
