
import 'package:flutter/material.dart';
import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/core/constants/font_manager.dart';
import 'package:createhub/core/constants/style_manager.dart';
import 'package:createhub/mock/product.dart';

//TO DO
// Use the shared ProductModel
// Connect the add button to Cart
// Add localization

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

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.neutral800 : AppColors.cream,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 55,
              height: 55,
              child: product.imageUrl == null
                  ? Icon(Icons.image_outlined)
                  : Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.image_outlined);
                      },
                    ),
            ),
          ),

          const SizedBox(width: 10),

          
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
                  '★ ${product.rating}',
                  style: getRegularStyle(
                    fontFamily: FontConstants.balooThambi2,
                    color: colors.onSurfaceVariant,
                    fontSize: FontSize.s11,
                  ),
                ),
                Text(
                  'EGP ${product.price.toStringAsFixed(0)}',
                  style: getBoldStyle(
                    fontFamily: FontConstants.balooThambi2,
                    color: colors.onSurface,
                    fontSize: FontSize.s14,
                  ),
                ),
              ],
            ),
          ),

          
          IconButton.filled(
            onPressed: product.inStock ? onAdd : null,
            icon: const Icon(Icons.add, size: 18),
          ),
        ],
      ),
    );
  }
}
