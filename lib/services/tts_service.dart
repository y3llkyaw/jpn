import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts flutterTts = FlutterTts();

  TtsService() {
    _initialize();
  }

  Future<void> _initialize() async {
    await flutterTts.setLanguage("ja-JP");
    await flutterTts.setPitch(1.0);
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.awaitSpeakCompletion(true);
  }

  Future<void> speak(String text) async {
    try {
      // Ensure language is set before speaking
      await flutterTts.setLanguage("ja-JP");
      await flutterTts.stop();
      await flutterTts.speak(text);
    } catch (e) {
      print("TTS Error: $e");
    }
  }
}
