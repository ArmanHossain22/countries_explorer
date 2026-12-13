/// Everything about the remote API lives in one place, so changing
/// the endpoint (for example for a staging server) is a one-line change.
abstract final class ApiConstants {
  /// Free public GraphQL API with countries, continents and languages.
  static const graphqlEndpoint = 'https://countries.trevorblades.com/graphql';

  /// How long we wait for the server before giving up.
  static const requestTimeout = Duration(seconds: 15);
}
