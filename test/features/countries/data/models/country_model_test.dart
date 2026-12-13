import 'package:countries_explorer/features/countries/data/models/country_details_model.dart';
import 'package:countries_explorer/features/countries/data/models/country_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_data.dart';

void main() {
  group('CountryModel', () {
    test('fromJson parses a country and toEntity maps it', () {
      final json = (TestData.countriesJson['countries'] as List<dynamic>)
          .first as Map<String, dynamic>;

      final entity = CountryModel.fromJson(json).toEntity();

      expect(entity, TestData.bangladesh);
    });

    test('fromJson handles a missing capital', () {
      final json = (TestData.countriesJson['countries'] as List<dynamic>)[1]
          as Map<String, dynamic>;

      final entity = CountryModel.fromJson(json).toEntity();

      expect(entity, TestData.antarctica);
      expect(entity.capital, isNull);
    });
  });

  group('CountryDetailsModel', () {
    test('fromJson parses details and adds + to the phone code', () {
      final json =
          TestData.countryDetailsJson['country'] as Map<String, dynamic>;

      final entity = CountryDetailsModel.fromJson(json).toEntity();

      expect(entity, TestData.bangladeshDetails);
    });

    test('uses only the first phone code when there are several', () {
      final json = {
        ...TestData.countryDetailsJson['country'] as Map<String, dynamic>,
        'phone': '1340,1670',
      };

      final entity = CountryDetailsModel.fromJson(json).toEntity();

      expect(entity.phoneCode, '+1340');
    });
  });
}
