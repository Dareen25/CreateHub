import 'package:createhub/config/base_state/base_state.dart';
import 'package:createhub/core/errors/app_error.dart';
import 'package:createhub/core/errors/app_error_localizer.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/discovery_models.dart';
import '../../data/discovery_repository.dart';

/// Matches the Product Search state diagram: Idle, Loading, Results, NoResults, Error.
enum SearchStatus { idle, loading, results, noResults, error }

/// Everything the discovery screens show. Wrapped in the team's BaseState (loading / error / data).
class DiscoveryData extends Equatable {
  const DiscoveryData({
    required this.filter,
    this.categories = const [],
    this.catalog = const [],
    this.artworks = const [],
    this.favoriteIds = const {},
    this.searchStatus = SearchStatus.idle,
    this.query = '',
    this.searchSection,
    this.results = const [],
  });

  final List<ProductCategory> categories;
  final List<Product> catalog;
  final List<Artwork> artworks;

  /// Placeholder: favorites belong to another module. Replace with that module.
  final Set<String> favoriteIds;

  final SearchStatus searchStatus;
  final String query;
  final Section? searchSection;
  final ProductFilter filter;
  final List<Product> results;

  DiscoveryData copyWith({
    List<ProductCategory>? categories,
    List<Product>? catalog,
    List<Artwork>? artworks,
    Set<String>? favoriteIds,
    SearchStatus? searchStatus,
    String? query,
    Section? searchSection,
    bool clearSearchSection = false,
    ProductFilter? filter,
    List<Product>? results,
  }) =>
      DiscoveryData(
        categories: categories ?? this.categories,
        catalog: catalog ?? this.catalog,
        artworks: artworks ?? this.artworks,
        favoriteIds: favoriteIds ?? this.favoriteIds,
        searchStatus: searchStatus ?? this.searchStatus,
        query: query ?? this.query,
        searchSection: clearSearchSection ? null : (searchSection ?? this.searchSection),
        filter: filter ?? this.filter,
        results: results ?? this.results,
      );

  // ---- read helpers used by the screens ----
  /// Subcategories shown as icons in a section (artwork types live in the gallery tab instead).
  List<ProductCategory> categoriesOf(Section s) => categories.where((c) => !c.isMain && !c.isGalleryType && c.section == s).toList();

  /// Subcategories offered in the filter sheet.
  List<ProductCategory> filterCategories(Section? s) =>
      categories.where((c) => !c.isMain && !c.isGalleryType && (s == null || c.section == s)).toList();

  /// Artists' Gallery chips: paintings, digital_art, sketches (names come from Firestore).
  List<ProductCategory> get galleryTypes => categories.where((c) => !c.isMain && c.isGalleryType).toList();

  List<Product> browse(Section s, [ProductFilter? f]) => (f ?? ProductFilter()).apply(catalog.where((p) => p.section == s));

  List<Product> featured({String? categoryId}) {
    final list = catalog.where((p) => categoryId == null || p.categoryId == categoryId).toList()
      ..sort((a, b) => b.ratingAvg.compareTo(a.ratingAvg));
    return list; // customers see every published product
  }

  List<Artwork> galleryOf(String? type) => artworks.where((a) => type == null || a.type == type).toList();

  @override
  List<Object?> get props => [categories, catalog, artworks, favoriteIds, searchStatus, query, searchSection, filter, results];
}

class DiscoveryCubit extends Cubit<BaseState<DiscoveryData>> {
  DiscoveryCubit(this.repo) : super(BaseState(isLoading: true, data: DiscoveryData(filter: ProductFilter())));
  final DiscoveryRepository repo;
  List<Product> _raw = [];

  DiscoveryData get _d => state.data!;
  void _set(DiscoveryData d, {bool loading = false, String? error}) => emit(BaseState(isLoading: loading, data: d, errorMessage: error));

  Future<void> init() async {
    _set(_d, loading: true);
    try {
      final cats = await repo.categories();
      final prods = await repo.products(cats);
      final arts = await repo.artworks();
      _set(_d.copyWith(categories: cats, catalog: prods, artworks: arts));
    } catch (e) {
      debugPrint('[Discovery] load failed: $e');
      _set(_d, error: AppError.from(e).localize() + (kDebugMode ? '\n\n$e' : ''));
    }
  }

  void toggleFavorite(String id) {
    final f = {..._d.favoriteIds};
    f.contains(id) ? f.remove(id) : f.add(id);
    _set(_d.copyWith(favoriteIds: f));
  }

  Future<void> search(String q, {Section? section}) async {
    final query = q.trim();
    if (query.isEmpty) return clear();
    _set(_d.copyWith(searchStatus: SearchStatus.loading, query: query, searchSection: section, clearSearchSection: section == null));
    try {
      _raw = await repo.searchProducts(query, _d.categories, section: section);
      _emitResults();
    } catch (_) {
      _set(_d.copyWith(searchStatus: SearchStatus.error));
    }
  }

  void setFilter(ProductFilter f) {
    _set(_d.copyWith(filter: f));
    final s = _d.searchStatus;
    if (s == SearchStatus.results || s == SearchStatus.noResults) _emitResults();
  }

  void _emitResults() {
    final r = _d.filter.apply(_raw);
    _set(_d.copyWith(results: r, searchStatus: r.isEmpty ? SearchStatus.noResults : SearchStatus.results));
  }

  Future<void> retry() => search(_d.query, section: _d.searchSection);

  void clear() {
    _raw = [];
    _set(_d.copyWith(query: '', results: [], filter: ProductFilter(), searchStatus: SearchStatus.idle, clearSearchSection: true));
  }
}
