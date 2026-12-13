import 'package:countries_explorer/features/countries/domain/entities/country.dart';

/// A model knows the API's JSON shape. The entity does not.
///
/// If the API renames a field, only the model changes; the domain and UI
/// keep working.
class CountryModel {
  const CountryModel({
    required this.code,
    required this.name,
    required this.emoji,
    required this.continentName,
    this.capital,
  });

  factory CountryModel.fromJson(Map<String, dynamic> json) {
    final continent = json['continent'] as Map<String, dynamic>?;
    return CountryModel(
      code: json['code'] as String,
      name: json['name'] as String,
      emoji: json['emoji'] as String? ?? '',
      capital: json['capital'] as String?,
      continentName: continent?['name'] as String? ?? 'Unknown',
    );
  }

  final String code;
  final String name;
  final String emoji;
  final String continentName;
  final String? capital;

  Country toEntity() => Country(
        code: code,
        name: name,
        emoji: emoji,
        continent: continentName,
        capital: capital,
      );
}
