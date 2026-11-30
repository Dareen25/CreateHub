
import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/core/constants/font_manager.dart';
import 'package:createhub/core/constants/style_manager.dart';
import 'package:createhub/features/favorites/presentation/widgets/favorite_item_card.dart';
import 'package:createhub/mock/mock_products.dart';
import 'package:createhub/mock/product.dart';
import 'package:flutter/material.dart';

// TODO: Use the shared ProductModel when the Catalog feature is ready.
// TODO: Replace mock favorites with FavoritesCubit and Firestore data.
// TODO: Connect onMoveToCart when the Cart feature is ready.
// TODO: Handle login requirements when Authentication is ready.
// TODO: Add localization during integration.
// TODO: Update navigation with the team during integration.

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  ProductCategory? selectedCategory;

  // Temporary favorites data.
  List<Product> allFavorites = List.of(mockFavorites);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Filter products by the selected category.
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
            icon: const Icon(Icons.arrow_back, size: 20),
            style: IconButton.styleFrom(
              side: BorderSide(
                color: colors.outlineVariant,
              ),
            ),
          ),
        ),
        title: Text(
          'Favorites',
          style: getBoldStyle(
            fontFamily: FontConstants.balooThambi2,
            color: colors.onSurface,
            fontSize: FontSize.s20,
          ),
        ),
        actions: [
          // Total number of saved products.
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
              '${allFavorites.length} saved',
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
                buildFilter('All', null),
                buildFilter('Art Supplies', ProductCategory.artSupplies),
                buildFilter('Artworks', ProductCategory.artworks),
                buildFilter('Handmade', ProductCategory.handmade),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Favorites list and empty state.
          Expanded(
            child: favorites.isEmpty
                ? Center(
                    child: Text(
                      allFavorites.isEmpty
                          ? 'Nothing here yet'
                          : 'No favorites in this category',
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
                          setState(() {
                            allFavorites.remove(product);
                          });
                        },
                        // TODO: Pass the Cart action here.
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // Reusable category filter.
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
