import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

class SttService {
  final SpeechToText _stt = SpeechToText();

  Future<bool> initialize({Function(String status)? onStatus}) async {
    return await _stt.initialize(
      onStatus: (status) {
        debugPrint('STT Status: $status');
        if (onStatus != null) onStatus(status);
      },
      onError: (error) => debugPrint('STT Error: $error'),
    );
  }

  Future<void> startListening({
    required Function(String text, bool isFinal) onResult,
    required Function() onDone,
  }) async {
    await _stt.listen(
      onResult: (result) {
        onResult(result.recognizedWords, result.finalResult);
      },
      listenOptions: SpeechListenOptions(
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
        cancelOnError: true,
        partialResults: true,
      ),
    );
  }

  Future<void> stopListening() async {
    await _stt.stop();
  }

  bool get isListening => _stt.isListening;
}
