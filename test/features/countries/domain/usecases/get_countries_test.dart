import 'package:countries_explorer/core/error/failures.dart';
import 'package:countries_explorer/core/utils/result.dart';
import 'package:countries_explorer/features/countries/domain/entities/country.dart';
import 'package:countries_explorer/features/countries/domain/usecases/get_countries.dart';
import 'package:countries_explorer/features/countries/domain/usecases/get_country_details.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockCountriesRepository repository;

  setUp(() => repository = MockCountriesRepository());

  group('GetCountries', () {
    test('returns countries sorted by name', () async {
      when(
        () => repository.getCountries(
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer(
        (_) async => const Ok<List<Country>>([
          TestData.japan,
          TestData.bangladesh,
          TestData.antarctica,
        ]),
      );

      final result = await GetCountries(repository)();

      expect(
        (result as Ok<List<Country>>).value.map((c) => c.code),
        ['AQ', 'BD', 'JP'],
      );
    });

    test('passes failures through unchanged', () async {
      when(
        () => repository.getCountries(
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer((_) async => Err<List<Country>>(const NetworkFailure()));

      final result = await GetCountries(repository)();

      expect((result as Err<List<Country>>).failure, const NetworkFailure());
    });
  });

  group('GetCountryDetails', () {
    test('upper-cases the code before asking the repository', () async {
      when(() => repository.getCountryDetails('BD')).thenAnswer(
        (_) async => const Ok(TestData.bangladeshDetails),
      );

      await GetCountryDetails(repository)('bd');

      verify(() => repository.getCountryDetails('BD')).called(1);
    });
  });
}
