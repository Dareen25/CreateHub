
import 'package:flutter/material.dart';
import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/core/constants/font_manager.dart';
import 'package:createhub/core/constants/style_manager.dart';
import 'package:createhub/l10n/generated/app_localizations.dart';

class MessageInputWidget extends StatelessWidget {
  const MessageInputWidget({
    super.key,
    required this.controller,
    required this.onSend,
    this.isLoading = false,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    final borderColor = isDark
        ? AppColors.neutral800
        : AppColors.cardBorder;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.primary
            : AppColors.white,
        border: Border(
          top: BorderSide(color: borderColor),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (value) {
                if (!isLoading) {
                  onSend();
                }
              },
              decoration: InputDecoration(
                hintText: l10n.chatbotHint,
                hintStyle: getRegularStyle(
                  fontFamily: FontConstants.balooThambi2,
                  color: colors.onSurfaceVariant,
                  fontSize: FontSize.s12,
                ),
                filled: true,
                fillColor: isDark
                    ? AppColors.backgroundDark
                    : AppColors.background,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide(color: borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide(
                    color: colors.primary,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          IconButton.filled(
            tooltip: l10n.chatbotSend,
            onPressed: isLoading ? null : onSend,
            icon: const Icon(Icons.send_outlined),
          ),
        ],
      ),
    );
  }
}
