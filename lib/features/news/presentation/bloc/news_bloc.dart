import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/news_event.dart';
import '../../domain/repositories/news_repository.dart';

// Events
abstract class NewsEventBase extends Equatable {
  const NewsEventBase();

  @override
  List<Object?> get props => [];
}

class FetchNewsEvents extends NewsEventBase {
  final String? category;
  final String? query;

  const FetchNewsEvents({this.category, this.query});

  @override
  List<Object?> get props => [category, query];
}

class FilterNewsByCategory extends NewsEventBase {
  final String? category;

  const FilterNewsByCategory(this.category);

  @override
  List<Object?> get props => [category];
}

// States
abstract class NewsState extends Equatable {
  const NewsState();

  @override
  List<Object?> get props => [];
}

class NewsInitial extends NewsState {}

class NewsLoading extends NewsState {}

class NewsLoaded extends NewsState {
  final List<NewsEvent> events;
  final String? selectedCategory;

  const NewsLoaded({required this.events, this.selectedCategory});

  @override
  List<Object?> get props => [events, selectedCategory];
}

class NewsError extends NewsState {
  final String message;

  const NewsError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class NewsBloc extends Bloc<NewsEventBase, NewsState> {
  final NewsRepository repository;

  NewsBloc({required this.repository}) : super(NewsInitial()) {
    on<FetchNewsEvents>(_onFetchNewsEvents);
    on<FilterNewsByCategory>(_onFilterNewsByCategory);
  }

  Future<void> _onFetchNewsEvents(FetchNewsEvents event, Emitter<NewsState> emit) async {
    emit(NewsLoading());
    try {
      final events = await repository.getNewsEvents(
        category: event.category,
        query: event.query,
      );
      debugPrint('BLOC: Fetched ${events.length} events for category: ${event.category}');
      emit(NewsLoaded(events: events, selectedCategory: event.category));
    } catch (e) {
      emit(NewsError(e.toString()));
    }
  }

  Future<void> _onFilterNewsByCategory(FilterNewsByCategory event, Emitter<NewsState> emit) async {
    // Re-fetch with new category
    add(FetchNewsEvents(category: event.category));
  }
}
