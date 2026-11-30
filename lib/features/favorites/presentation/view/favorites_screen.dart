
import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/core/constants/font_manager.dart';
import 'package:createhub/core/constants/style_manager.dart';
import 'package:createhub/features/favorites/presentation/widgets/favorite_item_card.dart';
import 'package:createhub/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:createhub/config/base_state/base_state.dart';
import 'package:createhub/mock/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:createhub/l10n/generated/app_localizations.dart';

// TO DO
// Use the shared ProductModel when the Catalog feature is ready.
// Connect onMoveToCart when the Cart feature is ready.
// Handle login requirements during integration.
// Add error messages to the localization files.
// Update navigation with the team during integration.

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  ProductCategory? selectedCategory;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return BlocBuilder<FavoritesCubit, BaseState<List<Product>>>(
      builder: (context, state) {
        final allFavorites = state.data ?? [];
        List<Product> favorites = allFavorites;

        if (selectedCategory != null) {
          favorites = allFavorites
              .where((product) => product.category == selectedCategory)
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
              // Category filters.
              SizedBox(
                height: 45,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    buildFilter(l10n.allCategories, null),
                    buildFilter(l10n.artSupplies, ProductCategory.artSupplies),
                    buildFilter(l10n.artworks, ProductCategory.artworks),
                    buildFilter(l10n.handmade, ProductCategory.handmade),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Loading state.
              if (state.isLoading == true)
                const LinearProgressIndicator(),

              // Error state.
              if (state.errorMessage != null)
                Column(
                  children: [
                    Text(
                      isArabic
                          ? 'حدث خطأ، حاول مرة أخرى'
                          : 'Something went wrong',
                      style: TextStyle(color: colors.error),
                    ),
                    TextButton(
                      onPressed: state.isLoading == true
                          ? null
                          : () {
                              context.read<FavoritesCubit>().getFavorites();
                            },
                      child: Text(
                        isArabic ? 'إعادة المحاولة' : 'Retry',
                      ),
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
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: favorites.length,
                        itemBuilder: (context, index) {
                          final product = favorites[index];

                          return FavoriteItemCard(
                            product: product,
                            onRemove: () {
                              context
                                  .read<FavoritesCubit>()
                                  .removeFavorite(product);
                            },
                            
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

  
  Widget buildFilter(String title, ProductCategory? category) {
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
          color: isSelected ? colors.onPrimary : colors.onSurface,
        ),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
