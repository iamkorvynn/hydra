import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/utils/validation.dart';

void main() {
  group('HydraValidation edge cases', () {
    test('validateAmountMl trims whitespace and rejects negative numbers', () {
      expect(HydraValidation.validateAmountMl('  250  '), isNull);
      expect(HydraValidation.validateAmountMl('-100'), isNotNull);
      expect(HydraValidation.validateAmountMl(null), isNotNull);
    });

    test('validateDailyGoalMl accepts boundary values 500 and 10000', () {
      expect(HydraValidation.validateDailyGoalMl('500'), isNull);
      expect(HydraValidation.validateDailyGoalMl('10000'), isNull);
      expect(HydraValidation.validateDailyGoalMl('2500.5'), isNotNull);
    });

    test('validateBodyWeightKg handles boundary values and NaN/Infinity', () {
      expect(HydraValidation.validateBodyWeightKg('20'), isNull);
      expect(HydraValidation.validateBodyWeightKg('300'), isNull);
      expect(HydraValidation.validateBodyWeightKg('NaN'), isNotNull);
      expect(HydraValidation.validateBodyWeightKg('Infinity'), isNotNull);
    });

    test('validateNote allows null and trimmed 80-char strings', () {
      expect(HydraValidation.validateNote(null), isNull);
      expect(HydraValidation.validateNote('  ${'x' * 80}  '), isNull);
    });

    test('isValidReminderWindow rejects equal start/end and out-of-day bounds', () {
      expect(HydraValidation.isValidReminderWindow(480, 480), isFalse);
      expect(HydraValidation.isValidReminderWindow(-1, 600), isFalse);
      expect(HydraValidation.isValidReminderWindow(480, 1440), isFalse);
      expect(HydraValidation.isValidReminderWindow(0, 1439), isTrue);
    });

    test('isValidReminderInterval enforces 15..720 minute bounds', () {
      expect(HydraValidation.isValidReminderInterval(15), isTrue);
      expect(HydraValidation.isValidReminderInterval(720), isTrue);
      expect(HydraValidation.isValidReminderInterval(14), isFalse);
      expect(HydraValidation.isValidReminderInterval(721), isFalse);
    });
  });
}
