import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/validation.dart';

void main() {
  group('HydraValidation daily goal matrix', () {
    const valid = ['500', '1200', '2000', '2500', '4000', '10000'];
    for (final raw in valid) {
      test('accepts goal "$raw"', () {
        expect(HydraValidation.validateDailyGoalMl(raw), isNull);
      });
    }

    const invalid = ['', '499', '0', '-2000', '10001', '2000.0', 'two'];
    for (final raw in invalid) {
      test('rejects goal "$raw"', () {
        expect(HydraValidation.validateDailyGoalMl(raw), isNotNull);
      });
    }
  });
}
