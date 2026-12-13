import 'package:countries_explorer/core/error/failures.dart';
import 'package:countries_explorer/core/utils/result.dart';
import 'package:countries_explorer/features/countries/domain/entities/country.dart';
import 'package:countries_explorer/features/countries/domain/entities/country_details.dart';
import 'package:countries_explorer/features/countries/domain/repositories/countries_repository.dart';

/// A hand-written FAKE (not a mock): a small working implementation that
/// returns fixed data with no network.
///
/// Why a fake in integration tests? They test the whole app on a device:
/// real widgets, real BLoCs, real navigation. Only the network is
/// replaced, so a slow or broken API can never make CI fail.
class FakeCountriesRepository implements CountriesRepository {
  FakeCountriesRepository({this.failuresBeforeSuccess = 0});

  /// How many times getCountries fails before it works. Used to test the
  /// "error, then Retry" flow.
  int failuresBeforeSuccess;

  static const countries = [
    Country(
      code: 'BD',
      name: 'Bangladesh',
      emoji: '🇧🇩',
      continent: 'Asia',
      capital: 'Dhaka',
    ),
    Country(
      code: 'JP',
      name: 'Japan',
      emoji: '🇯🇵',
      continent: 'Asia',
      capital: 'Tokyo',
    ),
    Country(
      code: 'FR',
      name: 'France',
      emoji: '🇫🇷',
      continent: 'Europe',
      capital: 'Paris',
    ),
  ];

  static const _details = {
    'BD': CountryDetails(
      code: 'BD',
      name: 'Bangladesh',
      nativeName: 'Bangladesh',
      emoji: '🇧🇩',
      continent: 'Asia',
      phoneCode: '+880',
      languages: ['Bengali'],
      capital: 'Dhaka',
      currency: 'BDT',
    ),
  };

  @override
  Future<Result<List<Country>>> getCountries({
    bool forceRefresh = false,
  }) async {
    // A tiny delay so the loading spinner actually appears, like real life.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (failuresBeforeSuccess > 0) {
      failuresBeforeSuccess--;
      return Err(const NetworkFailure('Fake network error'));
    }
    return const Ok(countries);
  }

  @override
  Future<Result<CountryDetails>> getCountryDetails(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final details = _details[code];
    if (details == null) {
      return Err(const NotFoundFailure());
    }
    return Ok(details);
  }
}
