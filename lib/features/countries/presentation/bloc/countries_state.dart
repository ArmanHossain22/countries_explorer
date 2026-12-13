part of 'countries_bloc.dart';

enum CountriesStatus { initial, loading, success, failure }

/// One state class with a [status] field (instead of separate Loading /
/// Loaded / Error classes) because the list screen must keep the search
/// text and the loaded countries while it refreshes or filters.
final class CountriesState extends Equatable {
  const CountriesState({
    this.status = CountriesStatus.initial,
    this.countries = const [],
    this.query = '',
    this.errorMessage,
  });

  final CountriesStatus status;

  /// Every country we loaded, sorted by name.
  final List<Country> countries;

  /// The current search text.
  final String query;

  final String? errorMessage;

  /// What the list shows: countries whose name or code matches [query].
  /// It is derived from the state, not stored, so it can never be out of
  /// sync with [countries] or [query].
  List<Country> get visibleCountries {
    final search = query.trim().toLowerCase();
    if (search.isEmpty) return countries;
    return countries
        .where(
          (country) =>
              country.name.toLowerCase().contains(search) ||
              country.code.toLowerCase() == search,
        )
        .toList();
  }

  CountriesState copyWith({
    CountriesStatus? status,
    List<Country>? countries,
    String? query,
    String? errorMessage,
  }) {
    return CountriesState(
      status: status ?? this.status,
      countries: countries ?? this.countries,
      query: query ?? this.query,
      // Not `?? this.errorMessage`: a new state clears an old error.
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, countries, query, errorMessage];
}
