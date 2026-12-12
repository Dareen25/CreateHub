import 'package:flutter/material.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../l10n/generated/app_localizations.dart';

class PromoCodeRow extends StatelessWidget {
  const PromoCodeRow({
    required this.controller,
    required this.onApply,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.neutral800 : AppColors.cardBorder;

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            textCapitalization: TextCapitalization.characters,
            style: TextStyle(
              color: isDark ? AppColors.neutral50 : AppColors.primary,
            ),
            decoration: InputDecoration(
              hintText: l10n.promoCodeHint,
              hintStyle: const TextStyle(color: AppColors.grey),
              filled: true,
              fillColor: isDark ? AppColors.neutral900 : AppColors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: isDark ? AppColors.mint : AppColors.primary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 50,
          child: FilledButton(
            onPressed: onApply,
            style: FilledButton.styleFrom(
              backgroundColor:
                  isDark ? AppColors.neutral800 : AppColors.cream,
              foregroundColor:
                  isDark ? AppColors.neutral50 : AppColors.primary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              l10n.apply,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
