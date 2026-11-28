import 'package:collabo/core/models/money.dart';
import 'package:collabo/core/utils/date_format.dart';
import 'package:collabo/core/utils/money_format.dart';
import 'package:collabo/core/utils/number_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatNaira', () {
    test('whole naira has no kobo', () {
      expect(formatNaira(const Money(100000)), '₦1,000');
      expect(formatNaira(const Money(0)), '₦0');
    });

    test('shows kobo when there is any', () {
      expect(formatNaira(const Money(150050)), '₦1,500.50');
      expect(formatNaira(const Money(5)), '₦0.05');
      expect(formatNaira(const Money(123456789)), '₦1,234,567.89');
    });

    test('can always show kobo', () {
      expect(formatNaira(const Money(100000), alwaysShowKobo: true), '₦1,000.00');
    });

    test('negative amounts', () {
      expect(formatNaira(const Money(-250000)), '-₦2,500');
    });
  });

  group('formatCount', () {
    test('abbreviates large numbers', () {
      expect(formatCount(999), '999');
      expect(formatCount(1000), '1K');
      expect(formatCount(1200), '1.2K');
      expect(formatCount(15300), '15.3K');
      expect(formatCount(2500000), '2.5M');
    });
  });

  group('date formats', () {
    test('formatEventDate', () {
      expect(formatEventDate(DateTime(2026, 11, 28)), 'Sat, 28 Nov');
    });

    test('formatTime', () {
      expect(formatTime(DateTime(2026, 1, 1, 0, 0)), '12:00 AM');
      expect(formatTime(DateTime(2026, 1, 1, 13, 5)), '1:05 PM');
      expect(formatTime(DateTime(2026, 1, 1, 12, 30)), '12:30 PM');
    });

    test('formatCountdown', () {
      expect(
        formatCountdown(const Duration(days: 2, hours: 3, minutes: 14, seconds: 9)),
        '2d 03h 14m 09s',
      );
      expect(formatCountdown(const Duration(hours: 1, minutes: 2, seconds: 3)), '01h 02m 03s');
      expect(formatCountdown(const Duration(minutes: 5, seconds: 3)), '05m 03s');
      expect(formatCountdown(const Duration(seconds: 9)), '9s');
      expect(formatCountdown(Duration.zero), '0s');
    });

    test('formatTimeLeft', () {
      expect(formatTimeLeft(const Duration(days: 3, hours: 2)), '3d left');
      expect(formatTimeLeft(const Duration(hours: 5)), '5h left');
      expect(formatTimeLeft(const Duration(minutes: 12)), '12m left');
      expect(formatTimeLeft(const Duration(seconds: 20)), 'Closing soon');
      expect(formatTimeLeft(Duration.zero), 'Closed');
    });
  });
}
