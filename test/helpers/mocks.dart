import 'package:bloc_test/bloc_test.dart';
import 'package:countries_explorer/core/network/graphql_service.dart';
import 'package:countries_explorer/features/countries/data/datasources/countries_remote_data_source.dart';
import 'package:countries_explorer/features/countries/domain/repositories/countries_repository.dart';
import 'package:countries_explorer/features/countries/domain/usecases/get_countries.dart';
import 'package:countries_explorer/features/countries/domain/usecases/get_country_details.dart';
import 'package:countries_explorer/features/countries/presentation/bloc/countries_bloc.dart';
import 'package:mocktail/mocktail.dart';

/// All mocks in one file, so every test uses the same ones.
///
/// With mocktail, a mock is just `class X extends Mock implements Y {}`.
/// No code generation needed (unlike mockito).
class MockGraphQLService extends Mock implements GraphQLService {}

class MockCountriesRemoteDataSource extends Mock
    implements CountriesRemoteDataSource {}

class MockCountriesRepository extends Mock implements CountriesRepository {}

class MockGetCountries extends Mock implements GetCountries {}

class MockGetCountryDetails extends Mock implements GetCountryDetails {}

/// MockBloc (from bloc_test) lets widget tests control the BLoC's state.
class MockCountriesBloc extends MockBloc<CountriesEvent, CountriesState>
    implements CountriesBloc {}
