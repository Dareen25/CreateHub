import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/cart_actions.dart';
import '../../../favorites/presentation/cubit/favorites_cubit.dart';
import '../../data/discovery_models.dart';
import 'catalog_image.dart';
import 'mini_buttons.dart';
import 'price_text.dart';
import 'section_style.dart';

class ArtworkCard extends StatelessWidget {
  const ArtworkCard({
    required this.artwork,
    required this.onTap,
    this.onFavorite,
    this.onAddToCart,
    super.key,
  });

  final Artwork artwork;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;
  final VoidCallback? onAddToCart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    // Create a unique favorites ID for artworks.
    final favoriteId = 'artwork:${artwork.id}';

    // // Watch favorites state.
    // final favoritesCubit = context.watch<FavoritesCubit?>();

    // final isFavorite =
    //     favoritesCubit?.isFavorite(favoriteId) ?? false;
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
                      CatalogImage(
                        url: artwork.imageUrl,
                        icon: Icons.brush_outlined,
                      ),

                      // Connect artwork to favorites.
                      // PositionedDirectional(
                      //   top: 8,
                      //   end: 8,
                      //   child: FavoriteButton(
                      //     selected: isFavorite,
                      //     onPressed: onFavorite ??
                      //         () {
                      //           favoritesCubit?.toggleFavorite(
                      //             favoriteId,
                      //           );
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
                            selected: ids.contains(favoriteId),
                            onPressed: onFavorite ??
                                () => favoritesCubit?.toggleFavorite(favoriteId),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                artwork.title.of(lang),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (artwork.artistName.isNotEmpty)
                Text(
                  AppLocalizations.of(context)!.byArtist(
                    artwork.artistName,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    decoration: TextDecoration.underline,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: PriceText(price: artwork.price),
                  ),
                  AddButton(
                    onPressed: onAddToCart ??
                        () => addArtworkToCart(context, artwork),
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