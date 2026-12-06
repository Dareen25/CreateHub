import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/discovery_models.dart';
import '../../data/discovery_repository.dart';
import 'discovery_state.dart';

/// Loads the catalog (categories, products, artworks) once and shares it with
/// Home, Search and the Artists' Gallery tab.
class DiscoveryCubit extends Cubit<DiscoveryState> {
  DiscoveryCubit(this._repository) : super(DiscoveryState());

  final DiscoveryRepository _repository;

  /// Loads the catalog. A no-op if it is already loaded or loading, unless
  /// [force] is true (pull-to-refresh / retry).
  Future<void> load({bool force = false}) async {
    if (state.isLoading) return;
    if (!force && state.status == DiscoveryStatus.success) return;

    emit(state.copyWith(status: DiscoveryStatus.loading, clearError: true));
    try {
      final results = await Future.wait<Object>([
        _repository.getCategories(),
        _repository.getProducts(),
        _repository.getArtworks(),
      ]);
      emit(
        state.copyWith(
          status: DiscoveryStatus.success,
          categories: results[0] as List<Category>,
          products: results[1] as List<Product>,
          artworks: results[2] as List<Artwork>,
        ),
      );
    } on DiscoveryException catch (error) {
      emit(
        state.copyWith(status: DiscoveryStatus.failure, errorCode: error.code),
      );
    } on Object {
      emit(
        state.copyWith(status: DiscoveryStatus.failure, errorCode: 'unknown'),
      );
    }
  }
}
