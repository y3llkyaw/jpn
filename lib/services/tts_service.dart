import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts flutterTts = FlutterTts();

  TtsService() {
    flutterTts.setLanguage("ja-JP");
    flutterTts.setPitch(1);
    flutterTts.setSpeechRate(0.9);
  }

  Future<void> speak(String text) async {
    await flutterTts.stop();
    await flutterTts.speak(text);
  }
}
