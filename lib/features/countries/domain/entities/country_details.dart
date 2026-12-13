import 'package:equatable/equatable.dart';

/// Everything the details screen shows about one country.
///
/// It is a separate entity from [Country] because the list query asks
/// for fewer fields than the details query. GraphQL lets each screen ask
/// for exactly the data it needs.
class CountryDetails extends Equatable {
  const CountryDetails({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.emoji,
    required this.continent,
    required this.phoneCode,
    required this.languages,
    this.capital,
    this.currency,
  });

  final String code;
  final String name;
  final String nativeName;
  final String emoji;
  final String continent;
  final String phoneCode;
  final List<String> languages;
  final String? capital;
  final String? currency;

  @override
  List<Object?> get props => [
        code,
        name,
        nativeName,
        emoji,
        continent,
        phoneCode,
        languages,
        capital,
        currency,
      ];
}
