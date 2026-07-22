import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../news/domain/entities/news_event.dart';
import '../../../news/domain/repositories/news_repository.dart';
import '../../domain/services/stt_service.dart';
import '../../domain/services/tts_service.dart';
import '../../domain/services/voice_command_parser.dart';

// Events
abstract class DrivingModeEvent extends Equatable {
  const DrivingModeEvent();
  @override
  List<Object?> get props => [];
}

class InitDrivingMode extends DrivingModeEvent {}
class StartVoiceListening extends DrivingModeEvent {}
class StopVoiceListening extends DrivingModeEvent {}
class ProcessVoiceResult extends DrivingModeEvent {
  final String text;
  const ProcessVoiceResult(this.text);
  @override
  List<Object?> get props => [text];
}

class UpdateMessage extends DrivingModeEvent {
  final String message;
  const UpdateMessage(this.message);
  @override
  List<Object?> get props => [message];
}

class ToggleMute extends DrivingModeEvent {}

// States
enum DrivingStatus { initial, onboarding, idle, listening, processing, speaking, error }

class DrivingModeState extends Equatable {
  final DrivingStatus status;
  final String message;
  final List<NewsEvent> currentEvents;
  final bool isOnboarded;

  const DrivingModeState({
    this.status = DrivingStatus.initial,
    this.message = "",
    this.currentEvents = const [],
    this.isOnboarded = false,
  });

  DrivingModeState copyWith({
    DrivingStatus? status,
    String? message,
    List<NewsEvent>? currentEvents,
    bool? isOnboarded,
  }) {
    return DrivingModeState(
      status: status ?? this.status,
      message: message ?? this.message,
      currentEvents: currentEvents ?? this.currentEvents,
      isOnboarded: isOnboarded ?? this.isOnboarded,
    );
  }

  @override
  List<Object?> get props => [status, message, currentEvents, isOnboarded];
}

// BLoC
class DrivingModeBloc extends Bloc<DrivingModeEvent, DrivingModeState> {
  final NewsRepository newsRepository;
  final SttService sttService;
  final TtsService ttsService;
  final VoiceCommandParser parser;

  DrivingModeBloc({
    required this.newsRepository,
    required this.sttService,
    required this.ttsService,
    required this.parser,
  }) : super(const DrivingModeState()) {
    on<InitDrivingMode>(_onInit);
    on<StartVoiceListening>(_onStartListening);
    on<StopVoiceListening>(_onStopListening);
    on<ProcessVoiceResult>(_onProcessResult);
    on<UpdateMessage>((event, emit) => emit(state.copyWith(message: event.message)));
    
    ttsService.setHandler(
      onStart: () {
        add(StopVoiceListening());
      },
      onCompletion: () {
        // Hands-free: start listening again after speaking
        add(StartVoiceListening());
      },
      onProgress: (word, start, end, text) {
        add(UpdateMessage(text.substring(0, end)));
      },
      onError: (err) => debugPrint("TTS Error: $err"),
    );
  }

  Future<void> _onInit(InitDrivingMode event, Emitter<DrivingModeState> emit) async {
    final ok = await sttService.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          // If it stops naturally without a final result, we might want to restart
          // but usually STT handles this or we handle it in onCompletion
        }
      }
    );
    if (ok) {
      emit(state.copyWith(status: DrivingStatus.idle));
      // Start listening immediately for hands-free
      add(StartVoiceListening());
    } else {
      emit(state.copyWith(status: DrivingStatus.error, message: "Could not init Voice Services"));
    }
  }

  Future<void> _onStartListening(StartVoiceListening event, Emitter<DrivingModeState> emit) async {
    if (state.status == DrivingStatus.speaking) {
      await ttsService.stop();
    }
    
    emit(state.copyWith(status: DrivingStatus.listening, message: "Listening..."));
    await sttService.startListening(
      onResult: (text, isFinal) {
        if (isFinal) {
          add(ProcessVoiceResult(text));
        } else {
          add(UpdateMessage(text));
        }
      },
      onDone: () {
        // Hands-free persistence: if it stopped without a result (timeout), restart
        Future.delayed(const Duration(milliseconds: 500), () {
          if (state.status == DrivingStatus.listening || state.status == DrivingStatus.idle) {
            add(StartVoiceListening());
          }
        });
      },
    );
  }

  Future<void> _onStopListening(StopVoiceListening event, Emitter<DrivingModeState> emit) async {
    await sttService.stopListening();
    if (state.status == DrivingStatus.listening) {
      emit(state.copyWith(status: DrivingStatus.idle));
    }
  }

  Future<void> _onProcessResult(ProcessVoiceResult event, Emitter<DrivingModeState> emit) async {
    if (event.text.isEmpty) {
      // Just keep listening if nothing was heard
      add(StartVoiceListening());
      return;
    }
    
    emit(state.copyWith(status: DrivingStatus.processing, message: event.text));
    
    final command = parser.parse(event.text);
    
    switch (command.intent) {
      case DrivingIntent.readLatest:
        await _handleReadLatest(emit);
        break;
      case DrivingIntent.filterByCategory:
        await _handleFilterByCategory(command.category, emit);
        break;
      case DrivingIntent.whatHappenedToday:
        await _handleReadLatest(emit); // Similar for now
        break;
      case DrivingIntent.unknown:
        await _speak("I didn't quite get that. Try asking for latest news or a specific topic like Politics.", emit);
        break;
    }
  }

  Future<void> _handleReadLatest(Emitter<DrivingModeState> emit) async {
    final news = await newsRepository.getNewsEvents();
    if (news.isEmpty) {
      await _speak("No news found at the moment.", emit);
      return;
    }
    
    // Grouping news by category
    final Map<String, List<NewsEvent>> groupedNews = {};
    for (var event in news) {
      final cat = event.category.isEmpty ? "General" : event.category;
      groupedNews.putIfAbsent(cat, () => []).add(event);
    }

    String report = "Here is a summary of all latest news, organized by category. ";
    
    groupedNews.forEach((category, events) {
      report += "In ${category.toUpperCase()}. ";
      for (var i = 0; i < events.length; i++) {
        report += "Headline ${i + 1}: ${events[i].title}. ";
      }
      report += " "; // Natural pause
    });
    
    report += "That covers all the latest updates. What would you like to hear more about?";
    
    emit(state.copyWith(currentEvents: news));
    await _speak(report, emit);
  }

  Future<void> _handleFilterByCategory(String? category, Emitter<DrivingModeState> emit) async {
    if (category == null) return;
    final news = await newsRepository.getNewsEvents(category: category);
    
    if (news.isEmpty) {
      await _speak("I couldn't find any news about $category.", emit);
      return;
    }

    String sourceDisplayName = category;
    if (category == 'world') sourceDisplayName = "BBC News";
    if (category == 'fox') sourceDisplayName = "Fox News";

    final top = news.first;
    String report = "The latest on $sourceDisplayName is: ${top.title}. ${top.description}";
    
    emit(state.copyWith(currentEvents: news));
    await _speak(report, emit);
  }

  Future<void> _speak(String text, Emitter<DrivingModeState> emit) async {
    emit(state.copyWith(status: DrivingStatus.speaking, message: text));
    await ttsService.speak(text);
  }

  @override
  Future<void> close() {
    sttService.stopListening();
    ttsService.stop();
    return super.close();
  }
}
