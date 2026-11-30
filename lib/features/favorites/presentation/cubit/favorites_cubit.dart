
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:createhub/config/base_state/base_state.dart';
import 'package:createhub/mock/product.dart';
import 'package:createhub/mock/mock_products.dart';

// TO DO
// Use the shared ProductModel when it is ready
// Replace mock data with FavoritesRepository
// Connect favorites to the authenticated user

class FavoritesCubit extends Cubit<BaseState<List<Product>>> {
  FavoritesCubit() : super(BaseState(data: List.of(mockFavorites)));

  // check if a product is already saved
  bool isFavorite(Product product) {
    final favorites = state.data ?? [];

    return favorites.any((item) => item.id == product.id);
  }

  // add a product to favorites
  void addFavorite(Product product) {
    if (isFavorite(product)) {
      return;
    }

    final favorites = List<Product>.of(state.data ?? []);
    favorites.add(product);

    emit(BaseState(data: favorites));
  }

  // remove a product from favorites
  void removeFavorite(Product product) {
    final favorites = List<Product>.of(state.data ?? []);
    favorites.removeWhere((item) => item.id == product.id);

    emit(BaseState(data: favorites));
  }

  // add or remove product when the heart is pressed
  void toggleFavorite(Product product) {
    if (isFavorite(product)) {
      removeFavorite(product);
    } else {
      addFavorite(product);
    }
  }
}
