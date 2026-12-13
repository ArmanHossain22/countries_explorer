import 'package:countries_explorer/core/error/failures.dart';

/// A value that is either a success ([Ok]) or a failure ([Err]).
///
/// Why: a repository method that returns `Result<T>` makes the error case
/// part of its type. The caller can't forget to handle it, because a
/// `switch` over a sealed class must cover both cases.
///
/// Many projects use `Either` from the `dartz` or `fpdart` packages for
/// this. Dart 3 sealed classes do the same job with no extra package.
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
