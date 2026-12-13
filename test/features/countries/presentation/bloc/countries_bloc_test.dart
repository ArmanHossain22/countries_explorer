import 'package:bloc_test/bloc_test.dart';
import 'package:countries_explorer/core/error/failures.dart';
import 'package:countries_explorer/core/utils/result.dart';
import 'package:countries_explorer/features/countries/domain/entities/country.dart';
import 'package:countries_explorer/features/countries/presentation/bloc/countries_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockGetCountries getCountries;

  const countries = [TestData.bangladesh, TestData.japan];

  setUp(() => getCountries = MockGetCountries());

  CountriesBloc buildBloc() => CountriesBloc(getCountries: getCountries);

  test('initial state is CountriesStatus.initial', () {
    expect(buildBloc().state, const CountriesState());
  });

  group('CountriesFetched', () {
    // blocTest: build the bloc, act on it, and check the states it emits
    // IN ORDER.
    blocTest<CountriesBloc, CountriesState>(
      'emits [loading, success] when the use case succeeds',
      setUp: () {
        when(() => getCountries(forceRefresh: any(named: 'forceRefresh')))
            .thenAnswer((_) async => const Ok<List<Country>>(countries));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CountriesFetched()),
      expect: () => const [
        CountriesState(status: CountriesStatus.loading),
        CountriesState(status: CountriesStatus.success, countries: countries),
      ],
    );

    blocTest<CountriesBloc, CountriesState>(
      'emits [loading, failure] with the message when the use case fails',
      setUp: () {
        when(() => getCountries(forceRefresh: any(named: 'forceRefresh')))
            .thenAnswer(
          (_) async => const Err<List<Country>>(NetworkFailure('offline')),
        );
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CountriesFetched()),
      expect: () => const [
        CountriesState(status: CountriesStatus.loading),
        CountriesState(
          status: CountriesStatus.failure,
          errorMessage: 'offline',
        ),
      ],
    );

    blocTest<CountriesBloc, CountriesState>(
      'passes forceRefresh to the use case',
      setUp: () {
        when(() => getCountries(forceRefresh: any(named: 'forceRefresh')))
            .thenAnswer((_) async => const Ok<List<Country>>(countries));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CountriesFetched(forceRefresh: true)),
      verify: (_) {
        verify(() => getCountries(forceRefresh: true)).called(1);
      },
    );
  });

  group('CountriesSearchChanged', () {
    blocTest<CountriesBloc, CountriesState>(
      'updates the query, and visibleCountries filters by it',
      build: buildBloc,
      seed: () => const CountriesState(
        status: CountriesStatus.success,
        countries: countries,
      ),
      act: (bloc) => bloc.add(const CountriesSearchChanged('jap')),
      expect: () => const [
        CountriesState(
          status: CountriesStatus.success,
          countries: countries,
          query: 'jap',
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.visibleCountries, [TestData.japan]);
      },
    );
  });

  group('CountriesState.visibleCountries', () {
    const state = CountriesState(countries: countries);

    test('returns all countries for an empty query', () {
      expect(state.visibleCountries, countries);
    });

    test('matches the exact code, ignoring case', () {
      expect(
        state.copyWith(query: 'bd').visibleCountries,
        [TestData.bangladesh],
      );
    });

    test('returns an empty list when nothing matches', () {
      expect(state.copyWith(query: 'zzz').visibleCountries, isEmpty);
    });
  });
}
