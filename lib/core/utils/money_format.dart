import 'package:collabo/core/models/money.dart';

/// Formats kobo as naira for display, for example ₦1,500 or ₦1,500.50.
/// Display only. It never changes the amount.
String formatNaira(Money amount, {bool alwaysShowKobo = false}) {
  final kobo = amount.kobo;
  final negative = kobo < 0;
  final absolute = kobo.abs();
  final naira = absolute ~/ 100;
  final remainder = absolute % 100;
  final grouped = naira.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (match) => ',',
      );
  final fraction = (alwaysShowKobo || remainder != 0)
      ? '.${remainder.toString().padLeft(2, '0')}'
      : '';
  return '${negative ? '-' : ''}₦$grouped$fraction';
}
