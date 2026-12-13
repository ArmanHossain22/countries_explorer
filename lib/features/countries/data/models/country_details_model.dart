import 'package:countries_explorer/features/countries/domain/entities/country_details.dart';

class CountryDetailsModel {
  const CountryDetailsModel({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.emoji,
    required this.continentName,
    required this.phone,
    required this.languages,
    this.capital,
    this.currency,
  });

  factory CountryDetailsModel.fromJson(Map<String, dynamic> json) {
    final continent = json['continent'] as Map<String, dynamic>?;
    final languages = (json['languages'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map((language) => language['name'] as String)
        .toList();

    return CountryDetailsModel(
      code: json['code'] as String,
      name: json['name'] as String,
      nativeName: json['native'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '',
      continentName: continent?['name'] as String? ?? 'Unknown',
      phone: json['phone'] as String? ?? '',
      languages: languages,
      capital: json['capital'] as String?,
      currency: json['currency'] as String?,
    );
  }

  final String code;
  final String name;
  final String nativeName;
  final String emoji;
  final String continentName;
  final String phone;
  final List<String> languages;
  final String? capital;
  final String? currency;

  CountryDetails toEntity() => CountryDetails(
        code: code,
        name: name,
        nativeName: nativeName,
        emoji: emoji,
        continent: continentName,
        // The API returns "880"; we show "+880". Multiple codes are
        // separated by commas in the API, for example "1340,1670".
        phoneCode: phone.isEmpty ? '' : '+${phone.split(',').first}',
        languages: languages,
        capital: capital,
        currency: currency,
      );
}
