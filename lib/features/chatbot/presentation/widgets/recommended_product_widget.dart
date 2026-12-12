import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/core/constants/font_manager.dart';
import 'package:createhub/core/constants/style_manager.dart';
import 'package:createhub/features/cart/presentation/cart_actions.dart';
import 'package:createhub/features/chatbot/models/chatbot_product.dart';
import 'package:createhub/l10n/generated/app_localizations.dart';

//this widget displays a recommended product with its image, name, price, rating, and an add button
//steps:
//1. display the product image, name, price, and rating
//2. if the product is out of stock, display an out of stock message and disable the add button
//3. if the product is in stock, call the onAdd callback when pressed
//4. translate the product name and category based on the app language
//5. format the price based on the app locale
//6. use the app theme colors for the text and background

class RecommendedProductCard extends StatelessWidget {
  const RecommendedProductCard({super.key, required this.product, this.onAdd});

  final ChatbotProduct product;

  //onAdd is a callback function that will be called when the add button is pressed
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';
    final isArtwork = product.id.startsWith('artwork:');

    // display the product name based on the app language
    final productName = isArabic && product.nameAr.isNotEmpty
        ? product.nameAr
        : product.nameEn;

    final price = NumberFormat(
      '#,##0.##',
      locale.toString(),
    ).format(product.price);

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.neutral800 : AppColors.cream,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          // Product image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 50,
              height: 55,
              child: product.imageUrl.isEmpty
                  ? const Icon(Icons.image_outlined)
                  : Image.network(
                      product.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.image_outlined);
                      },
                    ),
            ),
          ),

          const SizedBox(width: 8),

          // how to display the product name, category, rating, and price in a column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: getBoldStyle(
                    fontFamily: FontConstants.balooThambi2,
                    color: colors.onSurface,
                    fontSize: FontSize.s14,
                  ),
                ),
                Text(
                  isArtwork
                      ? getCategory(l10n)
                      : '${getCategory(l10n)} • ★ ${product.rating.toStringAsFixed(1)}',
                  style: getRegularStyle(
                    fontFamily: FontConstants.balooThambi2,
                    color: colors.onSurfaceVariant,
                    fontSize: FontSize.s11,
                  ),
                ),
                Text(
                  //we use the l10n to translate the price based on the app locale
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

          //check this
          IconButton(
            tooltip: product.inStock
                ? l10n.chatbotAddToCart
                : l10n.chatbotOutOfStock,
            onPressed: product.inStock
                ? (onAdd ?? () => addChatbotProductToCart(context, product))
                : null,
            icon: const Icon(Icons.add, size: 18),
          ),
        ],
      ),
    );
  }

  // Translate the product category
  String getCategory(AppLocalizations l10n) {
    switch (product.categoryId.trim().toLowerCase().replaceAll(' ', '_')) {
      case 'artists_art':
      case 'art_supplies_tools':
        return l10n.chatbotArtSupplies;

      case 'paintings':
      case 'digital_art':
      case 'digital':
      case 'sketches':
        return l10n.chatbotArtworks;
      case 'diy_makers':
      case 'arduino_kits':
      case 'electronics':
      case 'hand_tools':
      case 'materials':
        return l10n.chatbotDiyMakers;

      case 'handmade_gifts':
      case 'accessories':
      case 'custom_gifts':
      case 'gift_boxes':
      case 'home_decor':
        return l10n.chatbotHandmade;

      default:
        return product.categoryId.replaceAll('_', ' ');
    }
  }
}
