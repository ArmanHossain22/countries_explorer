part of 'country_details_cubit.dart';

/// Here we use one class PER state (sealed), unlike the list screen.
/// It fits a simple "load one thing" screen: the UI can `switch` over
/// the state and the compiler checks every case is handled.
sealed class CountryDetailsState extends Equatable {
  const CountryDetailsState();

  @override
  List<Object?> get props => [];
}

final class CountryDetailsInitial extends CountryDetailsState {
  const CountryDetailsInitial();
}

final class CountryDetailsLoading extends CountryDetailsState {
  const CountryDetailsLoading();
}

final class CountryDetailsLoaded extends CountryDetailsState {
  const CountryDetailsLoaded(this.details);

  final CountryDetails details;

  @override
  List<Object?> get props => [details];
}

final class CountryDetailsError extends CountryDetailsState {
  const CountryDetailsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
