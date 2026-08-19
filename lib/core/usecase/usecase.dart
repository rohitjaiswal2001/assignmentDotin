import '../result/result.dart';

/// Contract every use case follows. [Params] is [NoParams] when the call does
/// not need any input.
abstract interface class UseCase<Type, Params> {
  Future<Result<Type>> call(Params params);
}

class NoParams {
  const NoParams();
}
