import 'package:flutter_tts/flutter_tts.dart';

/// Thin singleton around [FlutterTts], configured once for German.
/// Errors (missing engine/voice on the device) are swallowed — speech is a
/// nice-to-have and must never break a review session.
class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _configured = false;

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    try {
      await _tts.setLanguage('de-DE');
      await _tts.setSpeechRate(0.45);
    } catch (_) {}
    _configured = true;
  }

  /// Speak [text] in German, interrupting anything currently being spoken.
  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    await _ensureConfigured();
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
