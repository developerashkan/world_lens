import 'dart:async';
import 'stt_service.dart';
import 'tts_service.dart';

class VoiceAssistantService {
  final SttService _sttService;
  final TtsService _ttsService;

  final _transcriptionController = StreamController<String>.broadcast();

  VoiceAssistantService({
    required this._sttService,
    required this._ttsService,
  });

  Stream<String> get transcriptionStream => _transcriptionController.stream;

  Future<void> init() async {
    await _sttService.initialize();
  }

  Future<void> startSession() async {
    await _sttService.startListening(
      onResult: (text, isFinal) {
        _transcriptionController.add(text);
      },
      onDone: () {
        // Handle session end if needed
      },
    );
  }

  Future<void> stopSession() async {
    await _sttService.stopListening();
  }

  Future<void> speak(String text) async {
    await _ttsService.speak(text);
  }

  void dispose() {
    _transcriptionController.close();
  }
}
