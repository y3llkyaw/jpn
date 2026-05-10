import 'dart:developer';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// A row returned from the [kanji] table.
class KanjiVgRow {
  const KanjiVgRow({
    required this.hex,
    required this.character,
    required this.strokes,
    required this.svgInner,
  });

  /// 5-digit lowercase hex code point, e.g. `"065e5"` for 日.
  final String hex;

  /// The actual Unicode character, e.g. `"日"`.
  final String character;

  /// Number of strokes (count of `<path>` elements in the SVG).
  final int strokes;

  /// Inner XML of the `<kanji>` element – all `<g>` / `<path>` children.
  /// Wrap this in an `<svg>` shell to render it directly.
  final String svgInner;

  /// Returns a complete, standalone SVG string ready for rendering.
  String get svg {
    final parsedSvgInner = svgInner
        .replaceAll('ns0:', 'kvg:')
        .replaceAll('xmlns:ns0=', 'xmlns:kvg=');
    return '''<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg"
     xmlns:kvg="http://kanjivg.tagaini.net"
     width="109" height="109" viewBox="0 0 109 109">
  <g id="kvg:StrokePaths_$hex"
     style="fill:none;stroke:#000000;stroke-width:3;stroke-linecap:round;stroke-linejoin:round;">
$parsedSvgInner
  </g>
</svg>''';
  }

  factory KanjiVgRow.fromMap(Map<String, Object?> map) => KanjiVgRow(
    hex: map['hex'] as String,
    character: map['character'] as String,
    strokes: map['strokes'] as int,
    svgInner: map['svg_inner'] as String,
  );
}

/// Singleton service that copies `kanjivg.db` from assets to the device's
/// documents directory on first launch, then provides fast SQLite queries.
///
/// Usage:
/// ```dart
/// await KanjiVgDatabase.instance.init();
/// final row = await KanjiVgDatabase.instance.findByCharacter('日');
/// ```
class KanjiVgDatabase {
  KanjiVgDatabase._();
  static final KanjiVgDatabase instance = KanjiVgDatabase._();

  static const String _assetPath = 'assets/data/kanjivg.db';
  static const String _dbName = 'kanjivg.db';

  Database? _db;

  // ──────────────────────────────────────────────────────────────────────────
  // Initialisation
  // ──────────────────────────────────────────────────────────────────────────

  /// Must be called once before any queries (e.g. in main() or a splash screen).
  /// Subsequent calls are no-ops.
  Future<void> init() async {
    if (_db != null) return;

    final dbDir = await getDatabasesPath();
    final dbPath = join(dbDir, _dbName);

    // Copy the bundled DB the first time (or if it was deleted).
    if (!File(dbPath).existsSync()) {
      log('KanjiVgDatabase: copying asset DB → $dbPath');
      final data = await rootBundle.load(_assetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await File(dbPath).writeAsBytes(bytes, flush: true);
      log(
        'KanjiVgDatabase: copy complete (${(bytes.length / 1024 / 1024).toStringAsFixed(2)} MB)',
      );
    }

    _db = await openDatabase(dbPath, readOnly: true);
    log('KanjiVgDatabase: opened (${await _rowCount()} kanji)');
  }

  Database get _database {
    assert(_db != null, 'Call KanjiVgDatabase.instance.init() first.');
    return _db!;
  }

  Future<int> _rowCount() async {
    final result = await _database.rawQuery(
      'SELECT COUNT(*) as cnt FROM kanji',
    );
    return result.first['cnt'] as int;
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Queries
  // ──────────────────────────────────────────────────────────────────────────

  /// Find a single kanji by its Unicode character (e.g. `'日'`).
  /// Returns `null` if not found.
  Future<KanjiVgRow?> findByCharacter(String char) async {
    final rows = await _database.query(
      'kanji',
      where: 'character = ?',
      whereArgs: [char],
      limit: 1,
    );
    return rows.isEmpty ? null : KanjiVgRow.fromMap(rows.first);
  }

  /// Find a single kanji by its 5-digit hex code point (e.g. `'065e5'`).
  /// Returns `null` if not found.
  Future<KanjiVgRow?> findByHex(String hex) async {
    final rows = await _database.query(
      'kanji',
      where: 'hex = ?',
      whereArgs: [hex.toLowerCase()],
      limit: 1,
    );
    return rows.isEmpty ? null : KanjiVgRow.fromMap(rows.first);
  }

  /// Returns all kanji with exactly [strokeCount] strokes.
  Future<List<KanjiVgRow>> findByStrokeCount(int strokeCount) async {
    final rows = await _database.query(
      'kanji',
      where: 'strokes = ?',
      whereArgs: [strokeCount],
    );
    return rows.map(KanjiVgRow.fromMap).toList();
  }

  /// Returns [limit] kanji ordered by hex code point, starting at [offset].
  /// Useful for paginated browsing.
  Future<List<KanjiVgRow>> paginate({int limit = 50, int offset = 0}) async {
    final rows = await _database.query(
      'kanji',
      orderBy: 'hex',
      limit: limit,
      offset: offset,
    );
    return rows.map(KanjiVgRow.fromMap).toList();
  }

  /// Looks up the ready-to-render SVG for [char].
  /// Returns `null` if the character is not in KanjiVG.
  Future<String?> svgForCharacter(String char) async {
    final row = await findByCharacter(char);
    return row?.svg;
  }

  /// Builds a complete `Map<character, svg>` for a given list of characters.
  /// Efficient: one query per call, not per character.
  Future<Map<String, String>> svgMapForCharacters(List<String> chars) async {
    if (chars.isEmpty) return {};

    final placeholders = List.filled(chars.length, '?').join(',');
    final rows = await _database.rawQuery(
      'SELECT character, hex, svg_inner FROM kanji WHERE character IN ($placeholders)',
      chars,
    );

    return {
      for (final row in rows)
        row['character'] as String: KanjiVgRow(
          hex: row['hex'] as String,
          character: row['character'] as String,
          strokes: 0, // not needed here
          svgInner: row['svg_inner'] as String,
        ).svg,
    };
  }

  /// Closes the database connection.
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
