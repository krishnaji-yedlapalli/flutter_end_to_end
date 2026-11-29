import 'package:flutter_tts/flutter_tts.dart';

/// A simple TTS service that speaks any given text aloud.
///
/// Callers are responsible for any "announce at most once" guard logic.
/// This service is stateless with respect to what has already been spoken —
/// it speaks whatever text it receives.
class CutOffAnnouncementService {
  final FlutterTts _tts = FlutterTts();

  CutOffAnnouncementService() {
    _init();
  }

  Future<void> _init() async {
    await _tts.setLanguage('en-US');
    // await _tts.setSpeechRate(0.5);
  }

  /// Speaks [text] aloud via the device TTS engine.
  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  /// Stops any ongoing speech and releases the TTS engine.
  Future<void> dispose() async {
    await _tts.stop();
  }
}
