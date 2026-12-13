import 'package:countries_explorer/features/countries/presentation/pages/countries_page.dart';
import 'package:material_ui/material_ui.dart';

/// The root widget: theme, title and the first screen.
///
/// It is separate from `main.dart` so integration tests can pump the app
/// after setting up their own (fake) dependencies.
class CountriesExplorerApp extends StatelessWidget {
  const CountriesExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Countries Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const CountriesPage(),
    );
  }
}
