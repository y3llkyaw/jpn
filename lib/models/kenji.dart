import 'package:nekogo/models/vocabulary.dart';

class Kenji {
  final String kanji;
  final String meaning;
  final String kunYomi;
  final List<String> onYomi;
  final List<Vocabulary> vocabulary;

  Kenji({
    required this.kanji,
    required this.meaning,
    required this.kunYomi,
    required this.onYomi,
    required this.vocabulary,
  });

  factory Kenji.fromMap(Map<String, dynamic> map) {
    return Kenji(
      kanji: map['kanji'] ?? '',
      meaning: map['meaning'] ?? '',
      kunYomi: map['kun_yomi'] ?? '',
      onYomi: List<String>.from(map['on_yomi'] ?? []),
      vocabulary: List<Vocabulary>.from(
        (map['vocabulary'] as List<dynamic>).map((e) => Vocabulary.fromMap(e)),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'kanji': kanji,
      'meaning': meaning,
      'kunYomi': kunYomi,
      'onYomi': onYomi,
      'vocabulary': vocabulary,
    };
  }
}
