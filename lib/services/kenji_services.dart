import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:nekogo/models/kenji.dart';

class KenjiServices {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<Kenji>> loadJsonData() async {
    final String response = await rootBundle.loadString(
      'assets/data/kenji_n5.json',
    );
    final data = await json.decode(response);
    List<Kenji> kenjis = [];
    await data.forEach((e) async {
      final Kenji kenji = Kenji.fromMap(e);
      kenjis.add(kenji);
    });
    return kenjis;
  }
}
