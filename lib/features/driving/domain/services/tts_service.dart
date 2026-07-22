import 'dart:io' show Platform;
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();

  TtsService() {
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    
    // Attempt to set a male voice
    await _setMaleVoice();
  }

  Future<void> _setMaleVoice() async {
    try {
      final voices = await _tts.getVoices;
      Map<String, dynamic>? maleVoice;

      for (var voice in voices) {
        final Map<String, dynamic> voiceMap = Map<String, dynamic>.from(voice);
        final String name = voiceMap["name"].toString().toLowerCase();
        final String locale = voiceMap["locale"].toString().toLowerCase();

        if (locale.contains("en-us") || locale.contains("en_us")) {
          if (Platform.isIOS) {
            if (voiceMap["gender"] == "male") {
              maleVoice = voiceMap;
              break;
            }
          } else if (Platform.isAndroid) {
            // Updated Android voice patterns: -x-iom- and -x-iol- are common Google male voices
            if (name.contains("male") || 
                name.contains("-x-iom-") || 
                name.contains("-x-iol-") ||
                name.contains("low")) {
              maleVoice = voiceMap;
              break;
            }
          }
        }
      }

      if (maleVoice != null) {
        await _tts.setVoice({"name": maleVoice["name"], "locale": maleVoice["locale"]});
      } else {
        // Fallback: Use a deeper pitch to simulate a male voice
        await _tts.setPitch(0.85);
      }
    } catch (e) {
      // Fallback on error
      await _tts.setPitch(0.85);
    }
  }

  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }

  void setHandler({
    required Function() onStart,
    required Function() onCompletion,
    required Function(String err) onError,
    Function(String word, int start, int end, String text)? onProgress,
  }) {
    _tts.setStartHandler(() => onStart());
    _tts.setCompletionHandler(() => onCompletion());
    _tts.setErrorHandler((msg) => onError(msg));
    if (onProgress != null) {
      _tts.setProgressHandler((String text, int start, int end, String word) {
        onProgress(word, start, end, text);
      });
    }
  }
}
