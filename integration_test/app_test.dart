import 'package:countries_explorer/app/app.dart';
import 'package:countries_explorer/core/constants/app_keys.dart';
import 'package:countries_explorer/core/di/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/fake_countries_repository.dart';

/// INTEGRATION tests run the whole app on a real device or emulator.
///
/// Run them with:   flutter test integration_test/app_test.dart
/// (an emulator or a phone must be connected).
void main() {
  // Connects the test to the device. Must be the first line.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // We pump the app widget ourselves instead of calling main(), so we can
  // set up FAKE dependencies first.
  Future<void> startApp(
    WidgetTester tester, {
    FakeCountriesRepository? repository,
  }) async {
    await resetDependencies();
    await initDependencies(
      countriesRepository: repository ?? FakeCountriesRepository(),
    );
    await tester.pumpWidget(const CountriesExplorerApp());
  }

  group('Countries Explorer', () {
    testWidgets('loads the list, searches, and opens a country',
        (tester) async {
      await startApp(tester);

      // Spinner first, then the list.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // pumpAndSettle waits until there are no more frames to draw
      // (animations finished, futures done).
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.countryTile('BD')), findsOneWidget);
      expect(find.byKey(AppKeys.countryTile('JP')), findsOneWidget);

      // Search narrows the list.
      await tester.enterText(find.byKey(AppKeys.searchField), 'bang');
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.countryTile('BD')), findsOneWidget);
      expect(find.byKey(AppKeys.countryTile('JP')), findsNothing);

      // Tapping a country opens its details.
      await tester.tap(find.byKey(AppKeys.countryTile('BD')));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.detailsView), findsOneWidget);
      expect(find.text('Dhaka'), findsOneWidget);
      expect(find.text('+880'), findsOneWidget);
      expect(find.text('Bengali'), findsOneWidget);

      // Back to the list, the search is kept.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.countryTile('BD')), findsOneWidget);
    });

    testWidgets('shows an error, then recovers after Retry', (tester) async {
      await startApp(
        tester,
        repository: FakeCountriesRepository(failuresBeforeSuccess: 1),
      );
      await tester.pumpAndSettle();

      expect(find.text('Fake network error'), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.retryButton));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.countryTile('FR')), findsOneWidget);
    });

    testWidgets('shows a message when search matches nothing',
        (tester) async {
      await startApp(tester);
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(AppKeys.searchField), 'zzzz');
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.emptyMessage), findsOneWidget);
    });
  });
}
