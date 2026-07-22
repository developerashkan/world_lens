import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/country.dart';
import '../../domain/repositories/country_repository.dart';

// Events
abstract class CountryEvent extends Equatable {
  const CountryEvent();

  @override
  List<Object?> get props => [];
}

class FetchCountryDetails extends CountryEvent {
  final String countryId;

  const FetchCountryDetails(this.countryId);

  @override
  List<Object?> get props => [countryId];
}

// States
abstract class CountryState extends Equatable {
  const CountryState();

  @override
  List<Object?> get props => [];
}

class CountryInitial extends CountryState {}

class CountryLoading extends CountryState {}

class CountryLoaded extends CountryState {
  final Country country;

  const CountryLoaded(this.country);

  @override
  List<Object?> get props => [country];
}

class CountryError extends CountryState {
  final String message;

  const CountryError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class CountryBloc extends Bloc<CountryEvent, CountryState> {
  final CountryRepository repository;

  CountryBloc({required this.repository}) : super(CountryInitial()) {
    on<FetchCountryDetails>(_onFetchCountryDetails);
  }

  Future<void> _onFetchCountryDetails(FetchCountryDetails event, Emitter<CountryState> emit) async {
    emit(CountryLoading());
    try {
      final country = await repository.getCountryById(event.countryId);
      emit(CountryLoaded(country));
    } catch (e) {
      emit(CountryError(e.toString()));
    }
  }
}
