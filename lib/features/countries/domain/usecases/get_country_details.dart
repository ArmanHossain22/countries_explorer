import 'package:countries_explorer/core/utils/result.dart';
import 'package:countries_explorer/features/countries/domain/entities/country_details.dart';
import 'package:countries_explorer/features/countries/domain/repositories/countries_repository.dart';

class GetCountryDetails {
  const GetCountryDetails(this._repository);

  final CountriesRepository _repository;

  /// [code] is the ISO country code, for example `BD`.
  Future<Result<CountryDetails>> call(String code) {
    return _repository.getCountryDetails(code.toUpperCase());
  }
}
