import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/core/constants/font_manager.dart';
import 'package:createhub/core/constants/style_manager.dart';
import 'package:createhub/features/cart/presentation/cart_actions.dart';
import 'package:createhub/features/favorites/presentation/widgets/favorite_item_card.dart';
import 'package:createhub/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:createhub/config/base_state/base_state.dart';
import 'package:createhub/features/discovery/data/discovery_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:createhub/l10n/generated/app_localizations.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  String? selectedCategory;

  String getCategory(Product product) {
    switch (product.categoryId) {
      case 'artists_art':
      case 'art_supplies_tools':
        return 'artSupplies';

      // Support artworks from the artworks collection.
      case 'artworks':
      case 'paintings':
      case 'digital_art':
      case 'sketches':
        return 'artworks';

      case 'diy_makers':
      case 'arduino_kits':
      case 'electronics':
      case 'hand_tools':
      case 'materials':
        return 'diy';

      case 'handmade_gifts':
      case 'accessories':
      case 'custom_gifts':
      case 'gift_boxes':
      case 'home_decor':
        return 'handmade';

      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<FavoritesCubit, BaseState<List<Product>>>(
      builder: (context, state) {
        final allFavorites = state.data ?? [];
        List<Product> favorites = allFavorites;

        if (selectedCategory != null) {
          favorites = allFavorites
              .where(
                (product) =>
                    getCategory(product) == selectedCategory,
              )
              .toList();
        }

        return Scaffold(
          appBar: AppBar(
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton.outlined(
                onPressed: () {
                  Navigator.maybePop(context);
                },
                icon: const BackButtonIcon(),
                iconSize: 20,
                style: IconButton.styleFrom(
                  side: BorderSide(
                    color: colors.outlineVariant,
                  ),
                ),
              ),
            ),
            title: Text(
              l10n.favorites,
              style: getBoldStyle(
                fontFamily: FontConstants.balooThambi2,
                color: colors.onSurface,
                fontSize: FontSize.s20,
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsetsDirectional.only(end: 16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.neutral800
                      : AppColors.cream,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n.savedProducts(allFavorites.length),
                  style: getRegularStyle(
                    fontFamily: FontConstants.balooThambi2,
                    color: colors.onSurface,
                    fontSize: FontSize.s11,
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              SizedBox(
                height: 45,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    buildFilter(l10n.allCategories, null),
                    buildFilter(l10n.artSupplies, 'artSupplies'),
                    buildFilter(l10n.artworks, 'artworks'),
                    buildFilter(l10n.diyMakers, 'diy'),
                    buildFilter(l10n.handmade, 'handmade'),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              if (state.isLoading == true)
                const LinearProgressIndicator(),

              if (state.errorMessage != null)
                Column(
                  children: [
                    Text(
                      l10n.favoritesError,
                      style: TextStyle(color: colors.error),
                    ),
                    TextButton(
                      onPressed: state.isLoading == true
                          ? null
                          : () {
                              context
                                  .read<FavoritesCubit>()
                                  .getFavorites();
                            },
                      child: Text(l10n.retry),
                    ),
                  ],
                ),

              Expanded(
                child: favorites.isEmpty
                    ? Center(
                        child: state.isLoading == true ||
                                state.errorMessage != null
                            ? const SizedBox.shrink()
                            : Text(
                                allFavorites.isEmpty
                                    ? l10n.emptyFavorites
                                    : l10n.emptyFavoritesCategory,
                              ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        itemCount: favorites.length,
                        itemBuilder: (context, index) {
                          final product = favorites[index];

                          return FavoriteItemCard(
                            product: product,
                            onRemove: () {
                              context
                                  .read<FavoritesCubit>()
                                  .removeFavorite(product.id);
                            },
                            onMoveToCart: () =>
                                addProductToCart(context, product),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildFilter(String title, String? category) {
    final colors = Theme.of(context).colorScheme;
    final bool isSelected = selectedCategory == category;

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(title),
        selected: isSelected,
        onSelected: (value) {
          setState(() {
            selectedCategory = category;
          });
        },
        showCheckmark: false,
        selectedColor: colors.primary,
        backgroundColor: colors.surface,
        side: BorderSide(
          color: colors.outlineVariant,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        labelStyle: TextStyle(
          fontFamily: FontConstants.balooThambi2,
          fontSize: FontSize.s12,
          color: isSelected
              ? colors.onPrimary
              : colors.onSurface,
        ),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}