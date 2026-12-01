
import 'package:createhub/features/chatbot/models/message.dart';
import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/core/constants/font_manager.dart';
import 'package:createhub/core/constants/style_manager.dart';
import 'package:createhub/features/chatbot/presentation/widgets/recommended_product_widget.dart';
import 'package:flutter/material.dart';

// TODO: Connect recommended products to Cart.

class MessageBubbleWidget extends StatelessWidget {
  const MessageBubbleWidget({
    super.key,
    required this.message,
  });

  final Message message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Align(
      alignment: message.isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: message.isUser
              ? colors.primary
              : isDark
                  ? AppColors.primary
                  : AppColors.white,
          border: Border.all(
            color: message.isUser
                ? colors.primary
                : isDark
                    ? AppColors.neutral800
                    : AppColors.cardBorder,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Message text.
            Text(
              message.content,
              style: getRegularStyle(
                fontFamily: FontConstants.balooThambi2,
                fontSize: FontSize.s14,
                color: message.isUser
                    ? colors.onPrimary
                    : colors.onSurface,
              ),
            ),

            // Recommended products.
            for (var product in message.products)
              RecommendedProductCard(product: product),
          ],
        ),
      ),
    );
  }
}
