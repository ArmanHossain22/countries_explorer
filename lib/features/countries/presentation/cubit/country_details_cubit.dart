import 'package:countries_explorer/core/utils/result.dart';
import 'package:countries_explorer/features/countries/domain/entities/country_details.dart';
import 'package:countries_explorer/features/countries/domain/usecases/get_country_details.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'country_details_state.dart';

/// A Cubit is a simpler BLoC: the UI calls METHODS instead of adding
/// events. Good for screens with one or two actions, like this one.
///
/// Rule of thumb: use a Cubit by default, and a Bloc when you need event
/// transformers (debounce, drop, restart) or an event log.
class CountryDetailsCubit extends Cubit<CountryDetailsState> {
  CountryDetailsCubit({required GetCountryDetails getCountryDetails})
      : _getCountryDetails = getCountryDetails,
        super(const CountryDetailsInitial());

  final GetCountryDetails _getCountryDetails;

  Future<void> load(String code) async {
    emit(const CountryDetailsLoading());

    final result = await _getCountryDetails(code);

    // The user may have left the screen while we waited.
    if (isClosed) return;

    switch (result) {
      case Ok(:final value):
        emit(CountryDetailsLoaded(value));
      case Err(:final failure):
        emit(CountryDetailsError(failure.message));
    }
  }
}
