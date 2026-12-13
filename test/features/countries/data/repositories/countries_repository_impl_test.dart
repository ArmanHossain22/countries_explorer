import 'package:countries_explorer/core/error/exceptions.dart';
import 'package:countries_explorer/core/error/failures.dart';
import 'package:countries_explorer/core/utils/result.dart';
import 'package:countries_explorer/features/countries/data/models/country_details_model.dart';
import 'package:countries_explorer/features/countries/data/models/country_model.dart';
import 'package:countries_explorer/features/countries/data/repositories/countries_repository_impl.dart';
import 'package:countries_explorer/features/countries/domain/entities/country.dart';
import 'package:countries_explorer/features/countries/domain/entities/country_details.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockCountriesRemoteDataSource remote;
  late CountriesRepositoryImpl repository;

  final models = (TestData.countriesJson['countries'] as List<dynamic>)
      .cast<Map<String, dynamic>>()
      .map(CountryModel.fromJson)
      .toList();

  setUp(() {
    remote = MockCountriesRemoteDataSource();
    repository = CountriesRepositoryImpl(remote);
  });

  group('getCountries', () {
    test('returns Ok with entities when the data source succeeds', () async {
      when(() => remote.getCountries(forceRefresh: any(named: 'forceRefresh')))
          .thenAnswer((_) async => models);

      final result = await repository.getCountries();

      expect(result, isA<Ok<List<Country>>>());
      expect(
        (result as Ok<List<Country>>).value,
        [TestData.bangladesh, TestData.antarctica],
      );
    });

    // One test per exception type: this is the main job of the repository.
    final cases = <Exception, Failure>{
      const NetworkException('offline'): const NetworkFailure('offline'),
      const ApiException('bad query'): const ServerFailure('bad query'),
      const FormatException('bad json'): const UnexpectedFailure(),
    };

    cases.forEach((exception, failure) {
      test('maps ${exception.runtimeType} to ${failure.runtimeType}',
          () async {
        when(
          () => remote.getCountries(forceRefresh: any(named: 'forceRefresh')),
        ).thenThrow(exception);

        final result = await repository.getCountries();

        expect(result, isA<Err<List<Country>>>());
        expect((result as Err<List<Country>>).failure, failure);
      });
    });
  });

  group('getCountryDetails', () {
    test('returns Ok with details', () async {
      final model = CountryDetailsModel.fromJson(
        TestData.countryDetailsJson['country'] as Map<String, dynamic>,
      );
      when(() => remote.getCountryDetails('BD'))
          .thenAnswer((_) async => model);

      final result = await repository.getCountryDetails('BD');

      expect((result as Ok<CountryDetails>).value, TestData.bangladeshDetails);
    });

    test('maps NotFoundException to NotFoundFailure', () async {
      when(() => remote.getCountryDetails('XX'))
          .thenThrow(const NotFoundException('missing'));

      final result = await repository.getCountryDetails('XX');

      expect(
        (result as Err<CountryDetails>).failure,
        const NotFoundFailure('missing'),
      );
    });
  });
}
