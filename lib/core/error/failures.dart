import 'package:equatable/equatable.dart';

/// Failures are RETURNED (not thrown) from repositories to the domain and
/// presentation layers. Each one carries a message that is safe to show
/// to the user.
///
/// `sealed` means the compiler knows every subtype, so a `switch` over a
/// Failure must handle all of them.
sealed class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No connection. Check your internet and try again.',
  ]);
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'The server returned an error.']);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Not found.']);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Something went wrong.']);
}
