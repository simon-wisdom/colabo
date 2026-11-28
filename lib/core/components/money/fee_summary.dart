import 'package:collabo/core/components/money/money_text.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/models/money.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// Price, fee and total, exactly as the server returned them. It never adds or
/// calculates anything. Shown before every payment is confirmed.
class FeeSummary extends StatelessWidget {
  const FeeSummary({
    required this.price,
    required this.fee,
    required this.total,
    super.key,
    this.priceLabel = 'Price',
    this.feeLabel = 'Colabo fee',
    this.totalLabel = 'Total',
    this.quantity,
  });

  final Money price;
  final Money fee;
  final Money total;
  final String priceLabel;
  final String feeLabel;
  final String totalLabel;

  /// Only shown as text, for example "x3". Not used in any calculation.
  final int? quantity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: context.colors.outline),
      ),
      child: Column(
        children: <Widget>[
          _FeeRow(
            label: quantity == null ? priceLabel : '$priceLabel x$quantity',
            amount: price,
          ),
          const SizedBox(height: AppSpacing.sm),
          _FeeRow(label: feeLabel, amount: fee),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(),
          ),
          _FeeRow(label: totalLabel, amount: total, emphasized: true),
        ],
      ),
    );
  }
}

class _FeeRow extends StatelessWidget {
  const _FeeRow({
    required this.label,
    required this.amount,
    this.emphasized = false,
  });

  final String label;
  final Money amount;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: emphasized
                ? context.text.titleSmall
                : context.text.bodyMedium?.copyWith(color: context.muted),
          ),
        ),
        MoneyText(
          amount,
          style: emphasized ? context.text.titleMedium : context.text.bodyMedium,
        ),
      ],
    );
  }
}
