import 'package:flutter/material.dart';

class LessonViewmodel extends ChangeNotifier {
  bool isList = false;

  void toggleView() {
    isList = !isList;
    notifyListeners();
  }
}
