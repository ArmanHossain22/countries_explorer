import 'dart:async';

import 'package:countries_explorer/core/constants/api_constants.dart';
import 'package:countries_explorer/core/error/exceptions.dart';
// The `graphql` package has its own classes with names like ours
// (for example NetworkException), so we import it with a prefix.
import 'package:graphql/client.dart' as graphql;

/// A thin wrapper around the `graphql` package.
///
/// Why wrap it?
/// 1. Only this file knows about the `graphql` package. If you switch to
///    another client (for example `ferry`), only this file changes.
/// 2. Data sources depend on this small interface, so in unit tests we
///    mock [GraphQLService] with plain maps instead of building
///    package-specific objects.
/// 3. Error handling is done once here: every failure becomes one of our
///    own exceptions ([NetworkException], [ApiException]).
abstract interface class GraphQLService {
  /// Runs a GraphQL query and returns the `data` map.
  ///
  /// Set [forceRefresh] to skip the cache (for pull-to-refresh).
  Future<Map<String, dynamic>> query(
    String document, {
    Map<String, dynamic> variables = const {},
    bool forceRefresh = false,
  });
}

class GraphQLServiceImpl implements GraphQLService {
  GraphQLServiceImpl(this._client);

  final graphql.GraphQLClient _client;

  /// Builds the client used in the real app.
  ///
  /// [graphql.GraphQLCache] keeps results in memory, so opening the list
  /// again does not hit the network.
  static graphql.GraphQLClient createClient() {
    return graphql.GraphQLClient(
      link: graphql.HttpLink(ApiConstants.graphqlEndpoint),
      cache: graphql.GraphQLCache(),
    );
  }

  @override
  Future<Map<String, dynamic>> query(
    String document, {
    Map<String, dynamic> variables = const {},
    bool forceRefresh = false,
  }) async {
    final graphql.QueryResult<Object?> result;
    try {
      result = await _client
          .query(
            graphql.QueryOptions(
              document: graphql.gql(document),
              variables: variables,
              // cacheFirst: use the cache if we have the data.
              // networkOnly: always ask the server (pull-to-refresh).
              fetchPolicy: forceRefresh
                  ? graphql.FetchPolicy.networkOnly
                  : graphql.FetchPolicy.cacheFirst,
            ),
          )
          .timeout(ApiConstants.requestTimeout);
    } on TimeoutException {
      throw const NetworkException('The request timed out.');
    }

    final exception = result.exception;
    if (exception != null) {
      // linkException = the request itself failed (offline, HTTP error...).
      if (exception.linkException != null) {
        throw const NetworkException();
      }
      // graphqlErrors = the server answered with errors in the response.
      final message = exception.graphqlErrors.isNotEmpty
          ? exception.graphqlErrors.first.message
          : 'Unknown GraphQL error.';
      throw ApiException(message);
    }

    final data = result.data;
    if (data == null) {
      throw const ApiException('The server returned no data.');
    }
    return data;
  }
}
