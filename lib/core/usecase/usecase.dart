import '../result/result.dart';

/// Contract every use case follows. [Params] is [NoParams] when the call does
/// not need any input.
abstract interface class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

class NoParams {
  const NoParams();
}
