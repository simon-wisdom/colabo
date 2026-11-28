import 'package:collabo/core/models/money.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/money_format.dart';
import 'package:flutter/material.dart';

/// The one place that shows an amount. Display only: it never calculates.
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.amount, {
    super.key,
    this.style,
    this.color,
    this.alwaysShowKobo = false,
    this.showPlus = false,
    this.textAlign,
  });

  final Money amount;
  final TextStyle? style;
  final Color? color;
  final bool alwaysShowKobo;

  /// Adds a plus sign to positive amounts, for credits.
  final bool showPlus;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final formatted = formatNaira(amount, alwaysShowKobo: alwaysShowKobo);
    final text = (showPlus && amount.kobo > 0) ? '+$formatted' : formatted;
    return Text(
      text,
      textAlign: textAlign,
      style: (style ?? context.text.titleMedium)?.copyWith(color: color),
    );
  }
}
