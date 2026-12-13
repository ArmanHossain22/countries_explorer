import 'package:countries_explorer/app/app.dart';
import 'package:countries_explorer/core/constants/app_keys.dart';
import 'package:countries_explorer/core/di/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// A SMOKE test against the REAL API (needs internet).
///
/// It is kept out of CI on purpose: if the public API is slow or down,
/// CI would fail for a reason that has nothing to do with our code.
/// Run it by hand before a release:
///   flutter test integration_test/live_api_test.dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('loads real countries from the GraphQL API', (tester) async {
    await resetDependencies();
    await initDependencies(); // the REAL repository
    await tester.pumpWidget(const CountriesExplorerApp());

    // Give the network up to 20 seconds.
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 20),
    );

    await tester.enterText(find.byKey(AppKeys.searchField), 'BD');
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.countryTile('BD')), findsOneWidget);
  });
}
