import 'package:countries_explorer/core/error/exceptions.dart';
import 'package:countries_explorer/features/countries/data/datasources/countries_remote_data_source.dart';
import 'package:countries_explorer/features/countries/data/graphql/countries_queries.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockGraphQLService service;
  late CountriesRemoteDataSourceImpl dataSource;

  // mocktail needs a sample value for `any()` on types it can't guess.
  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  // setUp runs before EVERY test, so each test starts clean.
  setUp(() {
    service = MockGraphQLService();
    dataSource = CountriesRemoteDataSourceImpl(service);
  });

  group('getCountries', () {
    test('sends the countries query and parses the result', () async {
      when(
        () => service.query(
          CountriesQueries.getCountries,
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer((_) async => TestData.countriesJson);

      final result = await dataSource.getCountries();

      expect(result.length, 2);
      expect(result.first.code, 'BD');
      verify(
        () => service.query(CountriesQueries.getCountries, forceRefresh: false),
      ).called(1);
    });

    test('passes forceRefresh to the service', () async {
      when(
        () => service.query(
          any(),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer((_) async => TestData.countriesJson);

      await dataSource.getCountries(forceRefresh: true);

      verify(
        () => service.query(CountriesQueries.getCountries, forceRefresh: true),
      ).called(1);
    });

    test('lets service exceptions through', () async {
      when(
        () => service.query(
          any(),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenThrow(const NetworkException());

      await expectLater(
        dataSource.getCountries(),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('getCountryDetails', () {
    test('sends the code as a GraphQL variable', () async {
      when(
        () => service.query(
          CountriesQueries.getCountryDetails,
          variables: {'code': 'BD'},
        ),
      ).thenAnswer((_) async => TestData.countryDetailsJson);

      final result = await dataSource.getCountryDetails('BD');

      expect(result.name, 'Bangladesh');
    });

    test('throws NotFoundException when the API returns null', () async {
      when(
        () => service.query(
          any(),
          variables: any(named: 'variables'),
        ),
      ).thenAnswer((_) async => {'country': null});

      await expectLater(
        dataSource.getCountryDetails('XX'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
