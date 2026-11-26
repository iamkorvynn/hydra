import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/validation.dart';

void main() {
  group('HydraValidation amount matrix', () {
    const valid = ['1', '50', '100', '250', '500', '1500', '5000', ' 330 '];
    for (final raw in valid) {
      test('accepts "$raw"', () {
        expect(HydraValidation.validateAmountMl(raw), isNull);
      });
    }

    const invalid = ['', '   ', '0', '-50', '5001', 'abc', '250.5', '1e3'];
    for (final raw in invalid) {
      test('rejects "$raw"', () {
        expect(HydraValidation.validateAmountMl(raw), isNotNull);
      });
    }
  });
}
