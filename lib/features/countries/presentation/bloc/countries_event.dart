part of 'countries_bloc.dart';

/// Events are things that HAPPENED (the user did something, the screen
/// opened). Name them in the past tense.
sealed class CountriesEvent extends Equatable {
  const CountriesEvent();

  @override
  List<Object?> get props => [];
}

/// The screen opened, or the user tapped "Retry" / pulled to refresh.
final class CountriesFetched extends CountriesEvent {
  const CountriesFetched({this.forceRefresh = false});

  final bool forceRefresh;

  @override
  List<Object?> get props => [forceRefresh];
}

/// The user typed in the search field.
final class CountriesSearchChanged extends CountriesEvent {
  const CountriesSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
