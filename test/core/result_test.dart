import 'package:flutter_test/flutter_test.dart';
import 'package:health_data_hub/core/error/failure.dart';
import 'package:health_data_hub/core/result/result.dart';

void main() {
  group('Result', () {
    test('ok folds to the data branch', () {
      const result = Result<int>.ok(7);

      expect(result.isOk, isTrue);
      expect(result.fold((_) => -1, (value) => value), 7);
    });

    test('err folds to the failure branch', () {
      const result = Result<int>.err(NotFoundFailure('nope'));

      expect(result.isOk, isFalse);
      expect(result.fold((f) => f.message, (_) => 'unused'), 'nope');
    });
  });
}
