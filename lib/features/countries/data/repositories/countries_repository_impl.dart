import 'package:countries_explorer/core/error/exceptions.dart';
import 'package:countries_explorer/core/error/failures.dart';
import 'package:countries_explorer/core/utils/result.dart';
import 'package:countries_explorer/features/countries/data/datasources/countries_remote_data_source.dart';
import 'package:countries_explorer/features/countries/domain/entities/country.dart';
import 'package:countries_explorer/features/countries/domain/entities/country_details.dart';
import 'package:countries_explorer/features/countries/domain/repositories/countries_repository.dart';

/// The data layer's implementation of the domain contract.
///
/// Its job:
/// 1. Call the data source(s).
/// 2. Convert models to entities.
/// 3. Catch exceptions and return Failures, so nothing above this layer
///    needs try/catch.
class CountriesRepositoryImpl implements CountriesRepository {
  const CountriesRepositoryImpl(this._remote);

  final CountriesRemoteDataSource _remote;

  @override
  Future<Result<List<Country>>> getCountries({
    bool forceRefresh = false,
  }) {
    return _guard(() async {
      final models = await _remote.getCountries(forceRefresh: forceRefresh);
      return models.map((model) => model.toEntity()).toList();
    });
  }

  @override
  Future<Result<CountryDetails>> getCountryDetails(String code) {
    return _guard(() async {
      final model = await _remote.getCountryDetails(code);
      return model.toEntity();
    });
  }

  /// Runs [action] and maps every exception to a [Failure] in one place.
  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on NotFoundException catch (e) {
      return Err(NotFoundFailure(e.message));
    } on ApiException catch (e) {
      return Err(ServerFailure(e.message));
    } on Object {
      // Parsing bugs and anything unexpected. In a real app, also log it
      // to Crashlytics here.
      return Err(const UnexpectedFailure());
    }
  }
}
