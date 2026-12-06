import 'package:createhub/features/favorites/data/repositories/favorites_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:createhub/config/base_state/base_state.dart';
import 'package:createhub/features/discovery/data/discovery_models.dart';

class FavoritesCubit extends Cubit<BaseState<List<Product>>> {
  FavoritesCubit(this.repository) : super(const BaseState());
  final FavoritesRepository repository;
  // Get saved products.
  Future<void> getFavorites() async {
    emit(BaseState(isLoading: true, data: state.data));

    try {
      final favorites = await repository.getFavorites();
      if (isClosed) return;
      emit(BaseState(data: favorites));
    } catch (e) {
      if (isClosed) return;

      emit(BaseState(
        data: state.data,
        errorMessage: e.toString(),
      ));
    }
  }
  // Check if a product is saved
  bool isFavorite(String productId) {
    final favorites = state.data ?? [];

    return favorites.any((item) => item.id == productId);
  }
  // Add a product.
  Future<void> addFavorite(String productId) async {
    if (state.isLoading == true ) {
      return;
    }
    emit(BaseState(isLoading: true, data: state.data));

    try {
      await repository.addFavorite(productId);

      if (isClosed) return;

      await getFavorites();
    } catch (e) {
      if (isClosed) return;

      emit(BaseState(
        data: state.data,
        errorMessage: e.toString(),
      ));
    }
  }
  // Remove a product.
  Future<void> removeFavorite(String productId) async {
    if (state.isLoading == true) {
      return;
    }
    emit(BaseState(isLoading: true, data: state.data));
    try {
      await repository.removeFavorite(productId);

      if (isClosed) return;

      await getFavorites();
    } catch (e) {
      if (isClosed) return;
      emit(BaseState(
        data: state.data,
        errorMessage: e.toString(),
      ));
    }
  }
  // Add or remove a product
  Future<void> toggleFavorite(String productId) async {
    if (isFavorite(productId)) {
      await removeFavorite(productId);
    } else {
      await addFavorite(productId);
    }
  }
}