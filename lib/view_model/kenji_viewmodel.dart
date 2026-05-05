import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter_kanjivg/flutter_kanjivg.dart';
import 'package:nekogo/models/kenji.dart';
import 'package:nekogo/services/kenji_services.dart';

/// Top-level helper for compute(): parses an SVG string into KvgData
/// so it runs off the main thread.
KvgData _parseKvg(String svg) {
  const parser = KanjiParser();
  return parser.parse(svg);
}

class KenjiViewmodel extends ChangeNotifier {
  final KenjiServices _services = KenjiServices();

  List<Kenji> _kenjis = [];
  List<Kenji> get kenjis => _kenjis;

  /// Complete map of kanji char → SVG string, built in a background isolate.
  Map<String, String> _svgMap = {};

  /// True once the SVG map has been fully built.
  bool _svgReady = false;
  bool get svgReady => _svgReady;

  Future<void> loadData() async {
    _kenjis = await _services.loadJsonData();
    notifyListeners(); // show kanji list immediately

    // Build the SVG map off the main thread; notify again when done
    _svgMap = await _services.buildSvgMap();
    _svgReady = true;
    log('KanjiVG: SVG map ready (${_svgMap.length} entries)');
    notifyListeners();
  }

  /// Synchronous O(1) lookup — call only after [svgReady] is true.
  String? getSvgSync(String kanji) => _svgMap[kanji];

  /// Parses the SVG into [KvgData] in a background isolate.
  /// Returns null if the kanji isn't in the map.
  Future<KvgData?> getKvgData(String kanji) async {
    final svg = _svgMap[kanji];
    if (svg == null) return null;
    return compute(_parseKvg, svg);
  }
}
