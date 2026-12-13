import 'package:equatable/equatable.dart';

/// A country as the UI and business logic see it (one row in the list).
///
/// Entities live in the DOMAIN layer: plain Dart, no JSON, no Flutter,
/// no packages except equatable. They describe the business, not the API.
class Country extends Equatable {
  const Country({
    required this.code,
    required this.name,
    required this.emoji,
    required this.continent,
    this.capital,
  });

  /// ISO 3166 code, for example `BD`.
  final String code;
  final String name;
  final String emoji;
  final String continent;

  /// Some territories (like Antarctica) have no capital.
  final String? capital;

  @override
  List<Object?> get props => [code, name, emoji, continent, capital];
}
