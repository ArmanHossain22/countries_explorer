import 'package:countries_explorer/core/error/exceptions.dart';
import 'package:countries_explorer/core/network/graphql_service.dart';
import 'package:countries_explorer/features/countries/data/graphql/countries_queries.dart';
import 'package:countries_explorer/features/countries/data/models/country_details_model.dart';
import 'package:countries_explorer/features/countries/data/models/country_model.dart';

/// Talks to the GraphQL API and returns MODELS.
///
/// Rule: data sources THROW exceptions; they never return Failures.
/// If you later add a local cache (SQLite, Hive), it becomes a second data
/// source, for example `CountriesLocalDataSource`, used by the repository.
abstract interface class CountriesRemoteDataSource {
  Future<List<CountryModel>> getCountries({bool forceRefresh = false});

  Future<CountryDetailsModel> getCountryDetails(String code);
}

class CountriesRemoteDataSourceImpl implements CountriesRemoteDataSource {
  const CountriesRemoteDataSourceImpl(this._service);

  final GraphQLService _service;

  @override
  Future<List<CountryModel>> getCountries({bool forceRefresh = false}) async {
    final data = await _service.query(
      CountriesQueries.getCountries,
      forceRefresh: forceRefresh,
    );

    final countries = data['countries'] as List<dynamic>? ?? const [];
    return countries
        .cast<Map<String, dynamic>>()
        .map(CountryModel.fromJson)
        .toList();
  }

  @override
  Future<CountryDetailsModel> getCountryDetails(String code) async {
    final data = await _service.query(
      CountriesQueries.getCountryDetails,
      variables: {'code': code},
    );

    final country = data['country'] as Map<String, dynamic>?;
    if (country == null) {
      // The API returns `country: null` for an unknown code.
      throw NotFoundException('No country found with code "$code".');
    }
    return CountryDetailsModel.fromJson(country);
  }
}
