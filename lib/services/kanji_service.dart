import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:nekogo/models/kenji.dart';

class KanjiService {

  /// Loads the list of kanji from the bundled JSON file.
  Future<List<Kenji>> loadJsonData() async {
    final String response = await rootBundle.loadString(
      'assets/data/kenji_n5.json',
    );
    final data = json.decode(response);
    return (data as List<dynamic>)
        .map((e) => Kenji.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  

  

}
