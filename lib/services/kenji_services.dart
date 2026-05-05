import 'dart:convert';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:nekogo/models/kenji.dart';
import 'package:nekogo/services/kanjivg_database.dart';

class KenjiServices {
  // ignore: unused_field
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ──────────────────────────────────────────────────────────────────────────
  // Kanji JSON (N5 list)
  // ──────────────────────────────────────────────────────────────────────────

  Future<List<Kenji>> loadJsonData() async {
    final String response = await rootBundle.loadString(
      'assets/data/kenji_n5.json',
    );
    final data = json.decode(response);
    return (data as List<dynamic>)
        .map((e) => Kenji.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // KanjiVG – SQLite-backed methods (fast, no XML parsing at runtime)
  // ──────────────────────────────────────────────────────────────────────────

  /// Returns the ready-to-render SVG for a single character.
  /// Delegates to [KanjiVgDatabase] (must be initialised first).
  Future<String?> svgForCharacter(String char) =>
      KanjiVgDatabase.instance.svgForCharacter(char);

  /// Returns a `Map<character, svgString>` for a list of characters.
  /// One SQL query for all characters – much more efficient than calling
  /// [svgForCharacter] in a loop.
  Future<Map<String, String>> svgMapForCharacters(List<String> chars) =>
      KanjiVgDatabase.instance.svgMapForCharacters(chars);

  /// Returns the complete kanji → SVG map for every kanji in the N5 list.
  Future<Map<String, String>> buildSvgMap() async {
    final kanjis = await loadJsonData();
    final chars = kanjis.map((k) => k.kanji).toList();
    final map = await svgMapForCharacters(chars);
    log('KanjiVG DB: loaded SVG for ${map.length}/${kanjis.length} N5 kanji');
    return map;
  }

  /// Looks up a kanji by character and logs the hex code-point.
  Future<void> loadKvgByCharacter(String char) async {
    final hex = char.runes.first.toRadixString(16).padLeft(5, '0');
    log('KanjiVG hex for "$char": $hex');
    final row = await KanjiVgDatabase.instance.findByCharacter(char);
    if (row != null) {
      log('  strokes: ${row.strokes}');
    } else {
      log('not found in DB');
    }
  }
}
