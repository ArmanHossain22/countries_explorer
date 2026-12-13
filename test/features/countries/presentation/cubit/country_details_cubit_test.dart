import 'package:bloc_test/bloc_test.dart';
import 'package:countries_explorer/core/error/failures.dart';
import 'package:countries_explorer/core/utils/result.dart';
import 'package:countries_explorer/features/countries/domain/entities/country_details.dart';
import 'package:countries_explorer/features/countries/presentation/cubit/country_details_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockGetCountryDetails getCountryDetails;

  setUp(() => getCountryDetails = MockGetCountryDetails());

  CountryDetailsCubit buildCubit() =>
      CountryDetailsCubit(getCountryDetails: getCountryDetails);

  blocTest<CountryDetailsCubit, CountryDetailsState>(
    'emits [loading, loaded] on success',
    setUp: () {
      when(() => getCountryDetails('BD')).thenAnswer(
        (_) async => const Ok<CountryDetails>(TestData.bangladeshDetails),
      );
    },
    build: buildCubit,
    act: (cubit) => cubit.load('BD'),
    expect: () => const [
      CountryDetailsLoading(),
      CountryDetailsLoaded(TestData.bangladeshDetails),
    ],
  );

  blocTest<CountryDetailsCubit, CountryDetailsState>(
    'emits [loading, error] on failure',
    setUp: () {
      when(() => getCountryDetails('XX')).thenAnswer(
        (_) async => const Err<CountryDetails>(NotFoundFailure('Not found.')),
      );
    },
    build: buildCubit,
    act: (cubit) => cubit.load('XX'),
    expect: () => const [
      CountryDetailsLoading(),
      CountryDetailsError('Not found.'),
    ],
  );
}
