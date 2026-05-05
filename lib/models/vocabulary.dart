import 'package:nekogo/models/enums.dart';

class Vocabulary {
  final int? id;
  final String word;
  final String? kanji;
  final String? romaji;
  final String meaning;
  final String? imageUrl;
  final String? example;
  final String? reading;
  final VocabType type;

  const Vocabulary({
    required this.id,
    required this.word,
    required this.kanji,
    required this.romaji,
    required this.meaning,
    required this.imageUrl,
    required this.reading,
    required this.example,
    required this.type,
  });

  factory Vocabulary.fromMap(Map<String, dynamic> map) {
    VocabType parseType(String? raw) {
      if (raw == null || raw.isEmpty) return VocabType.nothing;
      try {
        return VocabType.values.byName(raw);
      } catch (_) {
        return VocabType.nothing;
      }
    }

    return Vocabulary(
      id: map['order'] as int?,
      word: map['word'] as String? ?? '',
      kanji: map['kanji'] as String? ?? '',
      romaji: map['romaji'] as String? ?? '',
      meaning: map['meaning'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      example: map['example'] as String? ?? '',
      reading: map['reading'] as String? ?? '',
      type: parseType(map['type'] as String?),
    );
  }

  Map<String, dynamic> toMap() => {
    'word': word,
    'kanji': kanji,
    'romaji': romaji,
    'meaning': meaning,
    'imageUrl': imageUrl,
    'example': example,
    'type': type.name,
  };

  @override
  String toString() =>
      'Vocabulary($word [$romaji] — $meaning, type: ${type.name})';
}
