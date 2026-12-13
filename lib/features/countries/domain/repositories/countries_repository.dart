import 'package:countries_explorer/core/utils/result.dart';
import 'package:countries_explorer/features/countries/domain/entities/country.dart';
import 'package:countries_explorer/features/countries/domain/entities/country_details.dart';

/// The CONTRACT for getting countries, defined in the domain layer.
///
/// Why an abstract class here?
/// The domain layer says WHAT it needs; the data layer decides HOW
/// (GraphQL, REST, a local database...). This is the Dependency Inversion
/// principle. It is also why tests can swap in a fake repository.
abstract interface class CountriesRepository {
  Future<Result<List<Country>>> getCountries({bool forceRefresh = false});

  Future<Result<CountryDetails>> getCountryDetails(String code);
}
