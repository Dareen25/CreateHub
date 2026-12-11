import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/cart_actions.dart';
import '../../../favorites/presentation/cubit/favorites_cubit.dart';
import '../../data/discovery_models.dart';
import 'catalog_image.dart';
import 'mini_buttons.dart';
import 'price_text.dart';
import 'section_style.dart';

/// Product tile: image with heart + discount badge, name, seller, rating,
/// price and a round "+" button.
class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    required this.onTap,
    this.onFavorite,
    this.onAddToCart,
    super.key,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;
  final VoidCallback? onAddToCart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    // Watch favorites state to update the heart icon.
    // final favoritesCubit = context.watch<FavoritesCubit?>();
    // final isFavorite =
    //     favoritesCubit?.isFavorite(product.id) ?? false
    final favoritesCubit = context.read<FavoritesCubit?>();

    return Material(
      color: cardColor(context),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CatalogImage(url: product.mainImage),
                      if (product.hasDiscount)
                        PositionedDirectional(
                          top: 8,
                          start: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.coral,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '-${product.discountPercent}%',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),

                      // Connect the heart button to FavoritesCubit.
                      // PositionedDirectional(
                      //   top: 8,
                      //   end: 8,
                      //   child: FavoriteButton(
                      //     selected: isFavorite,
                      //     onPressed: onFavorite ??
                      //         () {
                      //           favoritesCubit?.toggleFavorite(product.id);
                      //         },
                      //   ),
                      // ),
                      PositionedDirectional(
                        top: 8,
                        end: 8,
                        child: ValueListenableBuilder<Set<String>>(
                          valueListenable:
                              favoritesCubit?.idsNotifier ?? ValueNotifier<Set<String>>({}),
                          builder: (context, ids, _) => FavoriteButton(
                            selected: ids.contains(product.id),
                            onPressed: onFavorite ??
                                () => favoritesCubit?.toggleFavorite(product.id),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.name.of(lang),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (product.sellerName.isNotEmpty)
                Text(
                  AppLocalizations.of(context)!.bySeller(product.sellerName),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              if (product.ratingCount > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: AppColors.yellow,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${product.ratingAvg.toStringAsFixed(1)} '
                        '(${product.ratingCount})',
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: PriceText(
                      price: product.effectivePrice,
                      oldPrice: product.hasDiscount ? product.price : null,
                    ),
                  ),
                  AddButton(
                    enabled: product.inStock,
                    onPressed: onAddToCart ??
                        () => addProductToCart(context, product),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}