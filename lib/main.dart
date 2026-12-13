import 'package:countries_explorer/app/app.dart';
import 'package:countries_explorer/core/di/injection_container.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  // Needed before doing async work (like setting up dependencies) in main.
  WidgetsFlutterBinding.ensureInitialized();

  await initDependencies();

  runApp(const CountriesExplorerApp());
}
