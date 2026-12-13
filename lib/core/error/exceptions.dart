/// Exceptions are THROWN by the data layer (data sources).
///
/// The repository catches them and turns them into [Failure]s, so the
/// rest of the app never has to deal with try/catch.
library;

/// The request could not reach the server (no internet, timeout, DNS...).
class NetworkException implements Exception {
  const NetworkException([this.message = 'Could not reach the server.']);
  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

/// The server answered, but with an error (for example GraphQL errors).
class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => 'ApiException: $message';
}

/// The server answered successfully, but the item does not exist.
class NotFoundException implements Exception {
  const NotFoundException(this.message);
  final String message;

  @override
  String toString() => 'NotFoundException: $message';
}
