import 'package:createhub/config/base_state/base_state.dart';
import 'package:createhub/core/errors/app_error.dart';
import 'package:createhub/core/errors/app_error_localizer.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../discovery/data/discovery_models.dart';
import '../../data/seller_config.dart';
import '../../data/seller_repository.dart';

/// What the seller sees on a listing. Follows the "Seller Product Management" state diagram.
enum ListingStatus { draft, pending, published, rejected, hidden }

ListingStatus statusOf(Product p) {
  switch (p.approvalStatus) {
    case ProductStatus.published:
      return p.isActive ? ListingStatus.published : ListingStatus.hidden;
    case ProductStatus.pending:
      return ListingStatus.pending;
    case ProductStatus.rejected:
      return ListingStatus.rejected;
    default:
      return ListingStatus.draft;
  }
}

class SellerData extends Equatable {
  const SellerData({
    this.loaded = false,
    this.notSeller = false,
    this.busy = false,
    this.name = '',
    this.categories = const [],
    this.products = const [],
    this.artworks = const [],
  });
  final bool loaded, notSeller, busy;
  final String name;
  final List<ProductCategory> categories;
  final List<Product> products;
  final List<Artwork> artworks;

  SellerData copyWith({
    bool? loaded,
    bool? notSeller,
    bool? busy,
    String? name,
    List<ProductCategory>? categories,
    List<Product>? products,
    List<Artwork>? artworks,
  }) =>
      SellerData(
        loaded: loaded ?? this.loaded,
        notSeller: notSeller ?? this.notSeller,
        busy: busy ?? this.busy,
        name: name ?? this.name,
        categories: categories ?? this.categories,
        products: products ?? this.products,
        artworks: artworks ?? this.artworks,
      );

  @override
  List<Object?> get props => [loaded, notSeller, busy, name, categories, products, artworks];
}

class SellerCubit extends Cubit<BaseState<SellerData>> {
  SellerCubit(this.repo, this.session) : super(const BaseState(isLoading: true, data: SellerData()));
  final SellerRepository repo;
  final SellerSession session;
  SellerIdentity? me;

  SellerData get _d => state.data!;
  void _set(SellerData d, {bool loading = false, String? error}) => emit(BaseState(isLoading: loading, data: d, errorMessage: error));

  Future<void> load() async {
    _set(_d, loading: true);
    try {
      me = await session.currentSeller();
      if (me == null) {
        _set(_d.copyWith(loaded: true, notSeller: true));
        return;
      }
      final cats = await repo.categories();
      final p = await repo.myProducts(me!.uid, cats);
      final a = await repo.myArtworks(me!.uid);
      _set(_d.copyWith(loaded: true, notSeller: false, name: me!.name, categories: cats, products: p, artworks: a));
    } catch (e) {
      debugPrint('[Seller] load failed: $e');
      _set(_d.copyWith(loaded: true), error: AppError.from(e).localize() + (kDebugMode ? '\n\n$e' : ''));
    }
  }

  // ---------- products ----------
  /// Status rules: submit -> pending. Plain save of a draft/rejected -> draft.
  /// Editing a pending/published product sends it (back) to pending for admin review.
  String _nextStatus(String current, bool submit) {
    if (submit) return ProductStatus.pending;
    if (current == ProductStatus.published || current == ProductStatus.pending) return ProductStatus.pending;
    return ProductStatus.draft;
  }

  /// Returns null on success, or an error text.
  Future<String?> saveProduct(Product draft, {required bool submit, List<PickedImage> newImages = const []}) async {
    final who = me;
    if (who == null) return 'Not signed in as seller';
    _set(_d.copyWith(busy: true));
    try {
      final urls = [...draft.imageUrls];
      for (final img in newImages) {
        final u = await repo.uploadImage('sellers/${who.uid}/products', img.bytes, img.name);
        if (u.isNotEmpty) urls.add(u);
      }
      final saved = await repo.saveProduct(draft.copyWith(imageUrls: urls, approvalStatus: _nextStatus(draft.approvalStatus, submit)));
      _set(_d.copyWith(busy: false, products: _upsert(_d.products, saved, (p) => p.id)));
      return null;
    } catch (e) {
      _set(_d.copyWith(busy: false));
      return AppError.from(e).localize();
    }
  }

  Future<String?> _quick(Product p) async {
    try {
      final saved = await repo.saveProduct(p);
      _set(_d.copyWith(products: _upsert(_d.products, saved, (x) => x.id)));
      return null;
    } catch (e) {
      return AppError.from(e).localize();
    }
  }

  /// Hide / show a published product (Published <-> Hidden).
  Future<String?> toggleHidden(Product p) => _quick(p.copyWith(isActive: !p.isActive));

  /// Manage availability. Does not need admin approval.
  Future<String?> updateStock(Product p, int stock) => _quick(p.copyWith(stock: stock));

  Future<String?> deleteProduct(Product p) async {
    try {
      await repo.deleteProduct(p.id);
      _set(_d.copyWith(products: _d.products.where((x) => x.id != p.id).toList()));
      return null;
    } catch (e) {
      return AppError.from(e).localize();
    }
  }

  // ---------- artworks ----------
  Future<String?> saveArtwork(Artwork draft, {List<PickedImage> newImages = const []}) async {
    final who = me;
    if (who == null) return 'Not signed in as seller';
    _set(_d.copyWith(busy: true));
    try {
      final urls = [...draft.imageUrls];
      for (final img in newImages) {
        final u = await repo.uploadImage('sellers/${who.uid}/artworks', img.bytes, img.name);
        if (u.isNotEmpty) urls.add(u);
      }
      final saved = await repo.saveArtwork(draft.copyWith(imageUrls: urls));
      _set(_d.copyWith(busy: false, artworks: _upsert(_d.artworks, saved, (a) => a.id)));
      return null;
    } catch (e) {
      _set(_d.copyWith(busy: false));
      return AppError.from(e).localize();
    }
  }

  Future<String?> toggleArtworkVisible(Artwork a) async {
    try {
      final saved = await repo.saveArtwork(a.copyWith(isActive: !a.isActive));
      _set(_d.copyWith(artworks: _upsert(_d.artworks, saved, (x) => x.id)));
      return null;
    } catch (e) {
      return AppError.from(e).localize();
    }
  }

  Future<String?> deleteArtwork(Artwork a) async {
    try {
      await repo.deleteArtwork(a.id);
      _set(_d.copyWith(artworks: _d.artworks.where((x) => x.id != a.id).toList()));
      return null;
    } catch (e) {
      return AppError.from(e).localize();
    }
  }

  List<T> _upsert<T>(List<T> list, T item, String Function(T) id) {
    final out = [...list];
    final i = out.indexWhere((x) => id(x) == id(item));
    i == -1 ? out.insert(0, item) : out[i] = item;
    return out;
  }
}
