import 'package:flutter/material.dart';

class LessonViewmodel extends ChangeNotifier {
  final int _lessonLength = 25;
  int get lessonLength => _lessonLength;
}
