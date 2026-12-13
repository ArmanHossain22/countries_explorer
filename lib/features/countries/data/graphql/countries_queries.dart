/// GraphQL documents for the countries feature.
///
/// Keeping queries in their own file (not inside the data source) makes
/// them easy to find, review and later move to `.graphql` files for code
/// generation.
abstract final class CountriesQueries {
  /// The list screen only needs these fields, so we ask only for these.
  /// That is the main win of GraphQL over a fixed REST response.
  static const getCountries = r'''
    query GetCountries {
      countries {
        code
        name
        emoji
        capital
        continent {
          name
        }
      }
    }
  ''';

  /// A query WITH A VARIABLE: `$code` is filled from the `variables` map.
  /// `ID!` means the variable is required (the `!`).
  static const getCountryDetails = r'''
    query GetCountryDetails($code: ID!) {
      country(code: $code) {
        code
        name
        native
        emoji
        capital
        currency
        phone
        continent {
          name
        }
        languages {
          name
        }
      }
    }
  ''';
}
