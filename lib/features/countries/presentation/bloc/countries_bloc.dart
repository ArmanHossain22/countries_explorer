import 'package:countries_explorer/core/utils/result.dart';
import 'package:countries_explorer/features/countries/domain/entities/country.dart';
import 'package:countries_explorer/features/countries/domain/usecases/get_countries.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'countries_event.dart';
part 'countries_state.dart';

/// Turns EVENTS (what happened) into STATES (what the UI shows).
///
/// The BLoC only knows about use cases and entities. It has no idea that
/// GraphQL exists, so it is easy to test with a mocked use case.
class CountriesBloc extends Bloc<CountriesEvent, CountriesState> {
  CountriesBloc({required GetCountries getCountries})
      : _getCountries = getCountries,
        super(const CountriesState()) {
    on<CountriesFetched>(_onFetched);
    on<CountriesSearchChanged>(_onSearchChanged);
  }

  final GetCountries _getCountries;

  Future<void> _onFetched(
    CountriesFetched event,
    Emitter<CountriesState> emit,
  ) async {
    emit(state.copyWith(status: CountriesStatus.loading));

    final result = await _getCountries(forceRefresh: event.forceRefresh);

    // The compiler forces us to handle both Ok and Err.
    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(status: CountriesStatus.success, countries: value),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: CountriesStatus.failure,
            errorMessage: failure.message,
          ),
        );
    }
  }

  void _onSearchChanged(
    CountriesSearchChanged event,
    Emitter<CountriesState> emit,
  ) {
    // Filtering happens locally in `visibleCountries`, so this is cheap.
    // For a search that calls the API, add a debounce with the
    // `bloc_concurrency` package or `stream_transform`.
    emit(state.copyWith(query: event.query, status: state.status));
  }
}
