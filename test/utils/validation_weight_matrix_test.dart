import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/validation.dart';

void main() {
  group('HydraValidation body weight matrix', () {
    const valid = ['20', '45.5', '70', '88.2', '150', '300'];
    for (final raw in valid) {
      test('accepts weight "$raw"', () {
        expect(HydraValidation.validateBodyWeightKg(raw, required: true), isNull);
      });
    }

    const invalid = ['19.9', '0', '-60', '300.1', 'abc', 'NaN', 'Infinity'];
    for (final raw in invalid) {
      test('rejects weight "$raw"', () {
        expect(
          HydraValidation.validateBodyWeightKg(raw, required: true),
          isNotNull,
        );
      });
    }
  });
}
