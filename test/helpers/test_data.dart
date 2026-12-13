import 'package:countries_explorer/features/countries/domain/entities/country.dart';
import 'package:countries_explorer/features/countries/domain/entities/country_details.dart';

/// Shared sample data for unit and widget tests.
///
/// The JSON maps copy the shape the real API returns, so the model tests
/// prove that our parsing matches the API.
abstract final class TestData {
  static const countriesJson = <String, dynamic>{
    'countries': [
      {
        'code': 'BD',
        'name': 'Bangladesh',
        'emoji': '🇧🇩',
        'capital': 'Dhaka',
        'continent': {'name': 'Asia'},
      },
      {
        'code': 'AQ',
        'name': 'Antarctica',
        'emoji': '🇦🇶',
        'capital': null,
        'continent': {'name': 'Antarctica'},
      },
    ],
  };

  static const countryDetailsJson = <String, dynamic>{
    'country': {
      'code': 'BD',
      'name': 'Bangladesh',
      'native': 'Bangladesh',
      'emoji': '🇧🇩',
      'capital': 'Dhaka',
      'currency': 'BDT',
      'phone': '880',
      'continent': {'name': 'Asia'},
      'languages': [
        {'name': 'Bengali'},
      ],
    },
  };

  static const bangladesh = Country(
    code: 'BD',
    name: 'Bangladesh',
    emoji: '🇧🇩',
    continent: 'Asia',
    capital: 'Dhaka',
  );

  static const antarctica = Country(
    code: 'AQ',
    name: 'Antarctica',
    emoji: '🇦🇶',
    continent: 'Antarctica',
  );

  static const japan = Country(
    code: 'JP',
    name: 'Japan',
    emoji: '🇯🇵',
    continent: 'Asia',
    capital: 'Tokyo',
  );

  static const bangladeshDetails = CountryDetails(
    code: 'BD',
    name: 'Bangladesh',
    nativeName: 'Bangladesh',
    emoji: '🇧🇩',
    continent: 'Asia',
    phoneCode: '+880',
    languages: ['Bengali'],
    capital: 'Dhaka',
    currency: 'BDT',
  );
}
