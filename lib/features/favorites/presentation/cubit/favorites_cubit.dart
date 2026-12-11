// import 'package:createhub/features/favorites/data/repositories/favorites_repository.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:createhub/config/base_state/base_state.dart';
// import 'package:createhub/features/discovery/data/discovery_models.dart';

// class FavoritesCubit extends Cubit<BaseState<List<Product>>> {
//   FavoritesCubit(this.repository) : super(const BaseState());
//   final FavoritesRepository repository;
//   // Get saved products.
//   Future<void> getFavorites() async {
//     emit(BaseState(isLoading: true, data: state.data));

//     try {
//       final favorites = await repository.getFavorites();
//       if (isClosed) return;
//       emit(BaseState(data: favorites));
//     } catch (e) {
//       if (isClosed) return;

//       emit(BaseState(
//         data: state.data,
//         errorMessage: e.toString(),
//       ));
//     }
//   }
//   // Check if a product is saved
//   bool isFavorite(String productId) {
//     final favorites = state.data ?? [];

//     return favorites.any((item) => item.id == productId);
//   }
//   // Add a product.
//   Future<void> addFavorite(String productId) async {
//     if (state.isLoading == true ) {
//       return;
//     }
//     emit(BaseState(isLoading: true, data: state.data));

//     try {
//       await repository.addFavorite(productId);

//       if (isClosed) return;

//       await getFavorites();
//     } catch (e) {
//       if (isClosed) return;

//       emit(BaseState(
//         data: state.data,
//         errorMessage: e.toString(),
//       ));
//     }
//   }
//   // Remove a product.
//   Future<void> removeFavorite(String productId) async {
//     if (state.isLoading == true) {
//       return;
//     }
//     emit(BaseState(isLoading: true, data: state.data));
//     try {
//       await repository.removeFavorite(productId);

//       if (isClosed) return;

//       await getFavorites();
//     } catch (e) {
//       if (isClosed) return;
//       emit(BaseState(
//         data: state.data,
//         errorMessage: e.toString(),
//       ));
//     }
//   }
//   // Add or remove a product
//   Future<void> toggleFavorite(String productId) async {
//     if (isFavorite(productId)) {
//       await removeFavorite(productId);
//     } else {
//       await addFavorite(productId);
//     }
//   }
// }
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:createhub/config/base_state/base_state.dart';
import 'package:createhub/features/discovery/data/discovery_models.dart';
import 'package:createhub/features/favorites/data/repositories/favorites_repository.dart';

class FavoritesCubit extends Cubit<BaseState<List<Product>>> {
  FavoritesCubit(this.repository) : super(const BaseState());

  final FavoritesRepository repository;

  final Set<String> _ids = {};

  final ValueNotifier<Set<String>> idsNotifier = ValueNotifier({});

  void _syncIds() => idsNotifier.value = Set<String>.of(_ids);

  @override
  Future<void> close() {
    idsNotifier.dispose();
    return super.close();
  }

  Future<void> getFavorites() async {
    emit(BaseState(isLoading: true, data: state.data));
    try {
      final favorites = await repository.getFavorites();
      if (isClosed) return;
      _ids
        ..clear()
        ..addAll(favorites.map((p) => p.id));
      _syncIds();
      emit(BaseState(data: favorites));
    } catch (e) {
      if (isClosed) return;
      emit(BaseState(data: state.data, errorMessage: e.toString()));
    }
  }

  bool isFavorite(String productId) => _ids.contains(productId);

  Future<void> toggleFavorite(String productId) async {
    if (isFavorite(productId)) {
      await removeFavorite(productId);
    } else {
      await addFavorite(productId);
    }
  }

  Future<void> addFavorite(String productId) async {
    if (_ids.contains(productId)) return;

    _ids.add(productId);
    _syncIds(); 

    try {
      await repository.addFavorite(productId);
      if (isClosed) return;
      _refreshList();
    } catch (e) {
      if (isClosed) return;
      _ids.remove(productId);
      _syncIds();
      emit(BaseState(data: state.data, errorMessage: e.toString()));
    }
  }

  Future<void> removeFavorite(String productId) async {
    if (!_ids.contains(productId)) return;

    _ids.remove(productId);
    _syncIds(); 
    emit(BaseState(
      data: (state.data ?? []).where((p) => p.id != productId).toList(),
    ));

    try {
      await repository.removeFavorite(productId);
    } catch (e) {
      if (isClosed) return;
      _ids.add(productId);
      _syncIds();
      emit(BaseState(data: state.data, errorMessage: e.toString()));
      getFavorites();
    }
  }

  Future<void> _refreshList() async {
    try {
      final favorites = await repository.getFavorites();
      if (isClosed) return;
      _ids
        ..clear()
        ..addAll(favorites.map((p) => p.id));
      _syncIds();
      emit(BaseState(data: favorites));
    } catch (_) {}
  }
}