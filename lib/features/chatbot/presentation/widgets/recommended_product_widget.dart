
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/core/constants/font_manager.dart';
import 'package:createhub/core/constants/style_manager.dart';
import 'package:createhub/mock/product.dart';
import 'package:createhub/l10n/generated/app_localizations.dart';

// Use the shared ProductModel.
// Connect the add button to Cart.

class RecommendedProductCard extends StatelessWidget {
  const RecommendedProductCard({
    super.key,
    required this.product,
    this.onAdd,
  });

  final Product product;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    final price = NumberFormat(
      '#,##0.##',
      Localizations.localeOf(context).toString(),
    ).format(product.price);

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.neutral800
            : AppColors.cream,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          // Product image.
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 50,
              height: 55,
              child: product.imageUrl == null
                  ? const Icon(Icons.image_outlined)
                  : Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.image_outlined);
                      },
                    ),
            ),
          ),

          const SizedBox(width: 8),

          // Product information.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: getBoldStyle(
                    fontFamily: FontConstants.balooThambi2,
                    color: colors.onSurface,
                    fontSize: FontSize.s14,
                  ),
                ),
                Text(
                  '${getCategory(l10n)} • ★ ${product.rating}',
                  style: getRegularStyle(
                    fontFamily: FontConstants.balooThambi2,
                    color: colors.onSurfaceVariant,
                    fontSize: FontSize.s11,
                  ),
                ),
                Text(
                  l10n.chatbotPrice(price),
                  style: getBoldStyle(
                    fontFamily: FontConstants.balooThambi2,
                    color: colors.onSurface,
                    fontSize: FontSize.s14,
                  ),
                ),

                if (!product.inStock)
                  Text(
                    l10n.chatbotOutOfStock,
                    style: TextStyle(
                      color: colors.error,
                      fontSize: FontSize.s11,
                    ),
                  ),
              ],
            ),
          ),

          // Add product to cart.
          IconButton.filled(
            tooltip: product.inStock
                ? l10n.chatbotAddToCart
                : l10n.chatbotOutOfStock,
            onPressed: product.inStock ? onAdd : null,
            icon: const Icon(Icons.add, size: 18),
          ),
        ],
      ),
    );
  }

  // Translate the product category.
  String getCategory(AppLocalizations l10n) {
    switch (product.category) {
      case ProductCategory.artSupplies:
        return l10n.chatbotArtSupplies;

      case ProductCategory.artworks:
        return l10n.chatbotArtworks;

      case ProductCategory.diyMakers:
        return l10n.chatbotDiyMakers;

      case ProductCategory.handmade:
        return l10n.chatbotHandmade;
    }
  }
}
