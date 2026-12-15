import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';

/// Text-to-speech. [speak] reports how much of the text has been spoken so
/// the chat bubble can type along with the voice.
class Voice {
  late final _tts = FlutterTts(); // created on first use (needs the engine)
  bool _ready = false;
  bool muted = false;

  Future<void> _init() async {
    if (_ready) return;
    _ready = true;
    await _tts.setSharedInstance(true);
    await _tts.setIosAudioCategory(IosTextToSpeechAudioCategory.playback, [IosTextToSpeechAudioCategoryOptions.duckOthers]);
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(.52); // iOS: .5 is natural pace
    await _tts.setPitch(1.0);
  }

  /// Speaks [text]; [onProgress] gets the number of characters spoken so far.
  /// Completes when speech ends (or right away when muted / no voice).
  Future<void> speak(String text, void Function(int chars) onProgress) async {
    final done = Completer<void>();
    var last = 0;
    Timer? fallback;

    void finish() {
      fallback?.cancel();
      onProgress(text.length);
      if (!done.isCompleted) done.complete();
    }

    // If speech never reports progress, type at reading pace instead.
    void typeAlong() {
      fallback = Timer.periodic(const Duration(milliseconds: 28), (t) {
        last = (last + 1).clamp(0, text.length);
        onProgress(last);
        if (last >= text.length) finish();
      });
    }

    if (muted) {
      typeAlong();
      return done.future;
    }
    try {
      await _init();
      var started = false;
      _tts.setProgressHandler((_, _, end, _) {
        started = true;
        if (end > last) onProgress(last = end);
      });
      _tts.setCompletionHandler(finish);
      _tts.setCancelHandler(finish);
      _tts.setErrorHandler((_) => finish());
      await _tts.speak(text);
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!started && !done.isCompleted) typeAlong();
      });
    } catch (_) {
      typeAlong();
    }
    return done.future;
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
