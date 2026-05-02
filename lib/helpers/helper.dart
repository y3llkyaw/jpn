import 'package:flutter/material.dart';
import 'package:nekogo/models/enums.dart';

class Helper {
  static String vocabTypeToString(VocabType type) {
    switch (type) {
      case VocabType.nothing:
        return "--";
      case VocabType.noun:
        return "N";
      case VocabType.verb1:
        return "V1";
      case VocabType.verb2:
        return "V2";
      case VocabType.verb3:
        return "V3";
      case VocabType.adj1:
        return "い Adj";
      case VocabType.adj2:
        return "な Adj";
    }
  }

  static Color vocabTypeToColor(VocabType? type) {
    if (type == null) {
      return Colors.grey;
    }
    switch (type) {
      case VocabType.nothing:
        return Colors.grey;
      case VocabType.noun:
        return Colors.green;
      case VocabType.verb1:
        return Colors.amber;
      case VocabType.verb2:
        return Colors.pink;
      case VocabType.verb3:
        return Colors.red;
      case VocabType.adj1:
        return Colors.blue;
      case VocabType.adj2:
        return Colors.cyan;
    }
  }
}
