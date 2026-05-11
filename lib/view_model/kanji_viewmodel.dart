import 'package:flutter/material.dart';
import 'package:nekogo/models/kenji.dart';
import 'package:nekogo/services/kanji_service.dart';
import 'package:nekogo/services/kanjivg_database.dart';

class KanjiViewmodel extends ChangeNotifier {
  final KanjiService _kanjiService = KanjiService();
  final KanjiVgDatabase _database = KanjiVgDatabase.instance;

  int _currentPageIndex = 0;
  int get currentPageIndex => _currentPageIndex;

  void setCurrentPageIndex(int index) {
    _currentPageIndex = index;
    notifyListeners();
  }

  List<Kenji> _kenjis = [];
  List<Kenji> get kenjis => _kenjis;

  final Map<String, String> _svgMap = {};
  Map<String, String> get svgMap => _svgMap;

  Future<void> loadData() async {
    try {
      _kenjis = await _kanjiService.loadJsonData();
      await buildSvgMap();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading kanji data: $e');
    }
  }

  Future<void> buildSvgMap() async {
    for (var kj in _kenjis) {
      KanjiVgRow? result = await _database.findByCharacter(kj.kanji);
      if (result != null) {
        _svgMap[kj.kanji] = result.svg;
      } else {
        debugPrint('Kanji: ${kj.kanji} not found in DB');
      }
    }
    notifyListeners();
  }
}
