import 'package:createhub/core/constants/font_manager.dart';
import 'package:createhub/core/constants/style_manager.dart';
import 'package:createhub/features/discovery/data/discovery_models.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:createhub/l10n/generated/app_localizations.dart';

// This widget displays a favorite product.
// Display the product name based on the selected language.
// Pass the FavoritesCubit remove action from FavoritesScreen.

class FavoriteItemCard extends StatelessWidget {
  const FavoriteItemCard({
    super.key,
    required this.product,
    required this.onRemove,
    this.onMoveToCart,
  });

  final Product product;
  final VoidCallback onRemove;
  final VoidCallback? onMoveToCart;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);

    // Display the product name based on the app language.
    final productName = product.name.of(locale.languageCode);

    // Format the product price after discount.
    final price = NumberFormat(
      '#,##0.##',
      locale.toString(),
    ).format(product.effectivePrice);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            // Product image.
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 72,
                height: 72,
                child: product.mainImage == null
                    ? ColoredBox(
                        color: colors.surfaceContainerHighest,
                        child: const Icon(Icons.image_outlined),
                      )
                    : Image.network(
                        product.mainImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return ColoredBox(
                            color: colors.surfaceContainerHighest,
                            child: const Icon(Icons.image_outlined),
                          );
                        },
                      ),
              ),
            ),

            const SizedBox(width: 12),

            // Product information.
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: getBoldStyle(
                      fontFamily: FontConstants.balooThambi2,
                      color: colors.onSurface,
                      fontSize: FontSize.s14,
                    ),
                  ),
                  Text(
                    l10n.productSeller(product.sellerName),
                    style: getRegularStyle(
                      fontFamily: FontConstants.balooThambi2,
                      color: colors.onSurfaceVariant,
                      fontSize: FontSize.s11,
                    ),
                  ),
                  Text(
                    l10n.productPrice(price),
                    style: getBoldStyle(
                      fontFamily: FontConstants.balooThambi2,
                      color: colors.onSurface,
                      fontSize: FontSize.s14,
                    ),
                  ),
                ],
              ),
            ),

            // Product actions.
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Remove product from favorites.
                InkWell(
                  onTap: onRemove,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.favorite,
                      color: Colors.red,
                      size: 20,
                    ),
                  ),
                ),

                const SizedBox(height: 4),

                // Disable the button if out of stock or not connected.
                FilledButton(
                  onPressed: product.inStock ? onMoveToCart : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    textStyle: const TextStyle(
                      fontFamily: FontConstants.balooThambi2,
                      fontSize: FontSize.s11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: Text(
                    product.inStock
                        ? l10n.moveToCart
                        : l10n.outOfStock,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}