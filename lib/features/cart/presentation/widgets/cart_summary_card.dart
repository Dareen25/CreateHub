import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../cubit/cart_state.dart';

class CartSummaryCard extends StatelessWidget {
  const CartSummaryCard({
    required this.state,
    super.key,
  });

  final CartState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final priceFormat = NumberFormat('#,##0');

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.neutral900 : AppColors.white;
    final borderColor = isDark ? AppColors.neutral800 : AppColors.cardBorder;
    final textColor = isDark ? AppColors.neutral50 : AppColors.primary;
    final discountColor = isDark ? AppColors.peach : AppColors.terracotta;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          _SummaryRow(
            label: l10n.subtotal,
            value: '${l10n.currencyEgp} ${priceFormat.format(state.subtotal)}',
          ),
          if (state.appliedPromoCode != null && state.discount > 0) ...[
            const SizedBox(height: 10),
            _SummaryRow(
              label: l10n.promoWithCode(state.appliedPromoCode!),
              value:
                  '-${l10n.currencyEgp} ${priceFormat.format(state.discount)}',
              valueColor: discountColor,
            ),
          ],
          const SizedBox(height: 10),
          _SummaryRow(
            label: l10n.deliveryCairo,
            value: '${l10n.currencyEgp} ${priceFormat.format(state.delivery)}',
          ),
          Divider(height: 24, color: borderColor),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.total,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
              ),
              Text(
                '${l10n.currencyEgp} ${priceFormat.format(state.total)}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor = isDark ? AppColors.neutral50 : AppColors.primary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.grey,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: valueColor ?? defaultColor,
              ),
        ),
      ],
    );
  }
}
