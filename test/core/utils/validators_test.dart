import 'package:collabo/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizePhone', () {
    test('turns local numbers into international ones', () {
      expect(normalizePhone('0801 234 5678'), '+2348012345678');
      expect(normalizePhone('08012345678'), '+2348012345678');
      expect(normalizePhone('8012345678'), '+2348012345678');
      expect(normalizePhone('2348012345678'), '+2348012345678');
    });

    test('keeps international numbers', () {
      expect(normalizePhone('+2348012345678'), '+2348012345678');
      expect(normalizePhone('+44 7700 900123'), '+447700900123');
      expect(normalizePhone('0044 7700 900123'), '+447700900123');
    });
  });

  group('validatePhone', () {
    test('rejects empty and invalid numbers', () {
      expect(validatePhone(null), isNotNull);
      expect(validatePhone('  '), isNotNull);
      expect(validatePhone('abc'), isNotNull);
      expect(validatePhone('0801'), isNotNull);
    });

    test('accepts valid numbers', () {
      expect(validatePhone('08012345678'), isNull);
      expect(validatePhone('+2348012345678'), isNull);
    });
  });

  test('maskPhone hides the middle', () {
    expect(maskPhone('+2348012345678'), '+234••••••5678');
    expect(maskPhone('12345'), '12345');
  });

  group('validateUsername', () {
    test('rejects bad usernames', () {
      expect(validateUsername(''), isNotNull);
      expect(validateUsername('ab'), isNotNull);
      expect(validateUsername('a' * 21), isNotNull);
      expect(validateUsername('1abc'), isNotNull);
      expect(validateUsername('ab cd'), isNotNull);
      expect(validateUsername('ab-cd'), isNotNull);
    });

    test('accepts good usernames', () {
      expect(validateUsername('ada'), isNull);
      expect(validateUsername('ada_lovelace1'), isNull);
    });
  });

  group('validateDisplayName', () {
    test('checks the length', () {
      expect(validateDisplayName(''), isNotNull);
      expect(validateDisplayName('A'), isNotNull);
      expect(validateDisplayName('A' * 41), isNotNull);
      expect(validateDisplayName('Ada'), isNull);
    });
  });
}
