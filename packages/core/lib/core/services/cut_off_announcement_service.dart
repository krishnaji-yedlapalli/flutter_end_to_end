import 'package:flutter_tts/flutter_tts.dart';

/// A simple TTS service that speaks any given text aloud.
///
/// Callers are responsible for any "announce at most once" guard logic.
/// This service is stateless with respect to what has already been spoken —
/// it speaks whatever text it receives.
///
/// [speak] completes only after the engine has finished speaking (on
/// platforms that report completion), so callers can speak several messages
/// one after another without them overlapping.
class CutOffAnnouncementService {
  final FlutterTts _tts = FlutterTts();

  late final Future<void> _ready = _init();

  CutOffAnnouncementService() {
    // Start engine setup eagerly; [speak] awaits it before the first message.
    _ready.ignore();
  }

  Future<void> _init() async {
    await _tts.setLanguage('en-US');
    await _tts.awaitSpeakCompletion(true);
    // await _tts.setSpeechRate(0.5);
  }

  /// Speaks [text] aloud via the device TTS engine and completes when the
  /// message has been spoken.
  Future<void> speak(String text) async {
    await _ready;
    await _tts.speak(text);
  }

  /// Stops any ongoing speech without releasing the service, so it can be
  /// used again afterwards.
  Future<void> stop() async {
    await _tts.stop();
  }

  /// Stops any ongoing speech and releases the TTS engine.
  Future<void> dispose() async {
    await stop();
  }
}
