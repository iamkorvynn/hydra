import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/validation.dart';

void main() {
  group('HydraValidation', () {
    test('validateAmountMl accepts valid integers in range', () {
      expect(HydraValidation.validateAmountMl('250'), isNull);
      expect(HydraValidation.validateAmountMl('1'), isNull);
      expect(HydraValidation.validateAmountMl('5000'), isNull);
    });

    test('validateAmountMl rejects empty, non-integer, and out-of-range', () {
      expect(HydraValidation.validateAmountMl(''), isNotNull);
      expect(HydraValidation.validateAmountMl('12.5'), isNotNull);
      expect(HydraValidation.validateAmountMl('0'), isNotNull);
      expect(HydraValidation.validateAmountMl('5001'), isNotNull);
    });

    test('validateDailyGoalMl enforces 500..10000 ml', () {
      expect(HydraValidation.validateDailyGoalMl('2000'), isNull);
      expect(HydraValidation.validateDailyGoalMl('499'), isNotNull);
      expect(HydraValidation.validateDailyGoalMl('10001'), isNotNull);
    });

    test('validateBodyWeightKg handles optional and required modes', () {
      expect(HydraValidation.validateBodyWeightKg(''), isNull);
      expect(
        HydraValidation.validateBodyWeightKg('', required: true),
        isNotNull,
      );
      expect(HydraValidation.validateBodyWeightKg('70.5'), isNull);
      expect(HydraValidation.validateBodyWeightKg('19'), isNotNull);
      expect(HydraValidation.validateBodyWeightKg('301'), isNotNull);
    });

    test('validateNote enforces max 80 characters', () {
      expect(HydraValidation.validateNote('After workout'), isNull);
      expect(HydraValidation.validateNote('a' * 81), isNotNull);
    });

    test('reminder window and interval validators check bounds', () {
      expect(HydraValidation.isValidReminderWindow(480, 1320), isTrue);
      expect(HydraValidation.isValidReminderWindow(1320, 480), isFalse);
      expect(HydraValidation.isValidReminderInterval(120), isTrue);
      expect(HydraValidation.isValidReminderInterval(10), isFalse);
    });
  });
}
