import 'package:countries_explorer/core/network/graphql_service.dart';
import 'package:countries_explorer/features/countries/data/datasources/countries_remote_data_source.dart';
import 'package:countries_explorer/features/countries/data/repositories/countries_repository_impl.dart';
import 'package:countries_explorer/features/countries/domain/repositories/countries_repository.dart';
import 'package:countries_explorer/features/countries/domain/usecases/get_countries.dart';
import 'package:countries_explorer/features/countries/domain/usecases/get_country_details.dart';
import 'package:countries_explorer/features/countries/presentation/bloc/countries_bloc.dart';
import 'package:countries_explorer/features/countries/presentation/cubit/country_details_cubit.dart';
import 'package:get_it/get_it.dart';

/// The service locator: one place that knows how to build every object.
///
/// Why: classes receive their dependencies through the constructor
/// instead of creating them. That is what lets tests pass in mocks and
/// fakes. `sl` = "service locator".
final sl = GetIt.instance;

/// Registers all dependencies. Call it once in `main()` before `runApp`.
///
/// [countriesRepository] lets integration tests replace the real
/// repository (which calls the internet) with a fake one, so the tests
/// are fast and never flaky because of the network.
Future<void> initDependencies({
  CountriesRepository? countriesRepository,
}) async {
  // ---------- Core ----------
  // Singleton: one instance shared by the whole app.
  sl
    ..registerLazySingleton(GraphQLServiceImpl.createClient)
    ..registerLazySingleton<GraphQLService>(() => GraphQLServiceImpl(sl()))

    // ---------- Countries: data ----------
    ..registerLazySingleton<CountriesRemoteDataSource>(
      () => CountriesRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<CountriesRepository>(
      () => countriesRepository ?? CountriesRepositoryImpl(sl()),
    )

    // ---------- Countries: domain ----------
    ..registerLazySingleton(() => GetCountries(sl()))
    ..registerLazySingleton(() => GetCountryDetails(sl()))

    // ---------- Countries: presentation ----------
    // Factory: a NEW BLoC every time a screen asks, because BlocProvider
    // closes it when the screen goes away. Never make a BLoC a singleton
    // unless it really must live for the whole app.
    ..registerFactory(() => CountriesBloc(getCountries: sl()))
    ..registerFactory(() => CountryDetailsCubit(getCountryDetails: sl()));
}

/// Removes every registration. Used by tests between runs.
Future<void> resetDependencies() => sl.reset();
