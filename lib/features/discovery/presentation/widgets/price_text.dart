import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';

String formatPrice(BuildContext context, double value) {
  final locale = Localizations.localeOf(context);
  final number = NumberFormat('#,##0.##', locale.toString()).format(value);
  final currency = AppLocalizations.of(context)!.currencyEgp;
  // "EGP 1,450" in English, "١٬٤٥٠ ج.م" in Arabic.
  return locale.languageCode == 'ar'
      ? '$number $currency'
      : '$currency $number';
}

/// "420 EGP", or "200 EGP" with the old price struck through.
class PriceText extends StatelessWidget {
  const PriceText({required this.price, this.oldPrice, super.key});

  final double price;
  final double? oldPrice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        Text(
          formatPrice(context, price),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (oldPrice != null)
          Text(
            formatPrice(context, oldPrice!),
            style: theme.textTheme.bodySmall?.copyWith(
              decoration: TextDecoration.lineThrough,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
