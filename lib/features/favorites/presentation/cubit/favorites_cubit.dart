
import 'package:createhub/features/favorites/data/repositories/favorites_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:createhub/config/base_state/base_state.dart';
import 'package:createhub/mock/product.dart';

// TO DO
// Use the shared ProductModel.
// Connect the cubit to the team's authentication flow.

class FavoritesCubit extends Cubit<BaseState<List<Product>>> {
  FavoritesCubit(this.repository) : super(const BaseState());

  final FavoritesRepository repository;

  // Get saved products.
  Future<void> getFavorites() async {
    emit(BaseState(isLoading: true, data: state.data));

    try {
      final favorites = await repository.getFavorites();

      emit(BaseState(data: favorites));
    } catch (e) {
      emit(BaseState(
        data: state.data,
        errorMessage: e.toString(),
      ));
    }
  }

  // Check if a product is saved.
  bool isFavorite(Product product) {
    final favorites = state.data ?? [];

    return favorites.any((item) => item.id == product.id);
  }

  // Add a product.
  Future<void> addFavorite(Product product) async {
    if (state.isLoading == true || isFavorite(product)) {
      return;
    }

    emit(BaseState(isLoading: true, data: state.data));

    try {
      await repository.addFavorite(product);
      await getFavorites();
    } catch (e) {
      emit(BaseState(
        data: state.data,
        errorMessage: e.toString(),
      ));
    }
  }

  // Remove a product.
  Future<void> removeFavorite(Product product) async {
    if (state.isLoading == true) {
      return;
    }

    emit(BaseState(isLoading: true, data: state.data));

    try {
      await repository.removeFavorite(product);
      await getFavorites();
    } catch (e) {
      emit(BaseState(
        data: state.data,
        errorMessage: e.toString(),
      ));
    }
  }

  // Add or remove a product.
  Future<void> toggleFavorite(Product product) async {
    if (isFavorite(product)) {
      await removeFavorite(product);
    } else {
      await addFavorite(product);
    }
  }
}
