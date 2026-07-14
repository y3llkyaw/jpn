import 'package:cloud_firestore/cloud_firestore.dart';

/// SRS record for a single kanji character.
/// Uses round-based SM-2 (same algorithm as lesson vocab).
class KanjiSrsRecord {
  final String kanji;

  final int repetitions;
  final double easinessFactor;
  final int intervalRounds;
  final int reviewInRound;

  // Classic date-based fields (kept for potential future use)
  final DateTime nextReview;

  KanjiSrsRecord({
    required this.kanji,
    this.repetitions = 0,
    this.easinessFactor = 2.5,
    this.intervalRounds = 0,
    this.reviewInRound = 0,
    DateTime? nextReview,
  }) : nextReview = nextReview ?? DateTime.now();

  factory KanjiSrsRecord.fromMap(Map<String, dynamic> map, String kanji) {
    return KanjiSrsRecord(
      kanji: kanji,
      repetitions: map['repetitions'] ?? 0,
      easinessFactor: (map['easinessFactor'] ?? 2.5).toDouble(),
      intervalRounds: map['intervalRounds'] ?? 0,
      reviewInRound: map['reviewInRound'] ?? 0,
      nextReview: map['nextReview'] != null
          ? (map['nextReview'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'repetitions': repetitions,
      'easinessFactor': easinessFactor,
      'intervalRounds': intervalRounds,
      'reviewInRound': reviewInRound,
      'nextReview': Timestamp.fromDate(nextReview),
    };
  }
}
