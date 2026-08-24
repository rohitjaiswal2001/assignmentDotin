import 'package:equatable/equatable.dart';

/// Anything the domain layer is allowed to fail with. Kept deliberately small,
/// the app only reads from a bundled dataset today but the seam is there for
/// when the real API lands.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not read the local health data.']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([
    super.message = 'We do not have a report for this yet.',
  ]);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([
    super.message = 'Something went wrong. Please retry.',
  ]);
}
