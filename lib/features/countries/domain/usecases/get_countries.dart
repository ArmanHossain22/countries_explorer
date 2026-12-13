import 'package:countries_explorer/core/utils/result.dart';
import 'package:countries_explorer/features/countries/domain/entities/country.dart';
import 'package:countries_explorer/features/countries/domain/repositories/countries_repository.dart';

/// One use case = one business action the user can do.
///
/// Here it only forwards to the repository, which looks like extra code.
/// It pays off when rules grow, for example "sort by name" or "hide
/// countries without a capital": that logic goes here, not in the BLoC
/// and not in the repository.
class GetCountries {
  const GetCountries(this._repository);

  final CountriesRepository _repository;

  Future<Result<List<Country>>> call({bool forceRefresh = false}) async {
    final result = await _repository.getCountries(forceRefresh: forceRefresh);
    return switch (result) {
      // Business rule: the list is always sorted by name.
      Ok(:final value) => Ok(
          [...value]..sort((a, b) => a.name.compareTo(b.name)),
        ),
      Err() => result,
    };
  }
}
