import 'package:bloc_test/bloc_test.dart';
import 'package:countries_explorer/core/constants/app_keys.dart';
import 'package:countries_explorer/features/countries/presentation/bloc/countries_bloc.dart';
import 'package:countries_explorer/features/countries/presentation/pages/countries_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

/// WIDGET tests check one screen in isolation: we give the view a mocked
/// BLoC in a fixed state and check what is drawn. They run without a
/// device and take milliseconds.
void main() {
  late MockCountriesBloc bloc;

  setUp(() => bloc = MockCountriesBloc());

  Future<void> pumpView(WidgetTester tester, CountriesState state) async {
    when(() => bloc.state).thenReturn(state);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<CountriesBloc>.value(
          value: bloc,
          child: const CountriesView(),
        ),
      ),
    );
  }

  testWidgets('shows a spinner while loading', (tester) async {
    await pumpView(
      tester,
      const CountriesState(status: CountriesStatus.loading),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows one tile per country on success', (tester) async {
    await pumpView(
      tester,
      const CountriesState(
        status: CountriesStatus.success,
        countries: [TestData.bangladesh, TestData.japan],
      ),
    );

    expect(find.byKey(AppKeys.countryTile('BD')), findsOneWidget);
    expect(find.byKey(AppKeys.countryTile('JP')), findsOneWidget);
    expect(find.text('Dhaka · Asia'), findsOneWidget);
  });

  testWidgets('shows the error and retries with forceRefresh', (tester) async {
    await pumpView(
      tester,
      const CountriesState(
        status: CountriesStatus.failure,
        errorMessage: 'No connection.',
      ),
    );

    expect(find.text('No connection.'), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.retryButton));

    verify(() => bloc.add(const CountriesFetched(forceRefresh: true)))
        .called(1);
  });

  testWidgets('typing in the search field sends CountriesSearchChanged',
      (tester) async {
    await pumpView(
      tester,
      const CountriesState(
        status: CountriesStatus.success,
        countries: [TestData.bangladesh],
      ),
    );

    await tester.enterText(find.byKey(AppKeys.searchField), 'ban');

    verify(() => bloc.add(const CountriesSearchChanged('ban'))).called(1);
  });

  testWidgets('shows a message when the search matches nothing',
      (tester) async {
    await pumpView(
      tester,
      const CountriesState(
        status: CountriesStatus.success,
        countries: [TestData.bangladesh],
        query: 'zzz',
      ),
    );

    expect(find.byKey(AppKeys.emptyMessage), findsOneWidget);
  });

  // whenListen is how you test a view reacting to a STREAM of states.
  testWidgets('updates when the state changes', (tester) async {
    whenListen(
      bloc,
      Stream.fromIterable(const [
        CountriesState(
          status: CountriesStatus.success,
          countries: [TestData.japan],
        ),
      ]),
      initialState: const CountriesState(status: CountriesStatus.loading),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<CountriesBloc>.value(
          value: bloc,
          child: const CountriesView(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(AppKeys.countryTile('JP')), findsOneWidget);
  });
}
