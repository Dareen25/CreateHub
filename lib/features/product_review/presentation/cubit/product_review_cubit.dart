import 'package:createhub/config/base_state/base_state.dart';
import 'package:createhub/core/errors/app_error.dart';
import 'package:createhub/core/errors/app_error_localizer.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../discovery/data/discovery_models.dart';
import '../../data/product_review_repository.dart';

class ReviewData extends Equatable {
  const ReviewData({this.loaded = false, this.notAdmin = false, this.busy = false, this.categories = const [], this.products = const []});
  final bool loaded, notAdmin, busy;
  final List<ProductCategory> categories;
  final List<Product> products;

  ReviewData copyWith({bool? loaded, bool? notAdmin, bool? busy, List<ProductCategory>? categories, List<Product>? products}) => ReviewData(
        loaded: loaded ?? this.loaded,
        notAdmin: notAdmin ?? this.notAdmin,
        busy: busy ?? this.busy,
        categories: categories ?? this.categories,
        products: products ?? this.products,
      );

  @override
  List<Object?> get props => [loaded, notAdmin, busy, categories, products];
}

/// Admin use cases: Review Submitted Products, Approve Product, Reject Product.
class ProductReviewCubit extends Cubit<BaseState<ReviewData>> {
  ProductReviewCubit(this.repo) : super(const BaseState(isLoading: true, data: ReviewData()));
  final ProductReviewRepository repo;
  AdminIdentity? _admin;

  ReviewData get _d => state.data!;
  void _set(ReviewData d, {bool loading = false, String? error}) => emit(BaseState(isLoading: loading, data: d, errorMessage: error));

  Future<void> load() async {
    _set(_d, loading: true);
    try {
      _admin = await repo.currentAdmin();
      if (_admin == null) {
        _set(_d.copyWith(loaded: true, notAdmin: true));
        return;
      }
      final cats = await repo.categories();
      final list = await repo.pendingProducts(cats);
      _set(_d.copyWith(loaded: true, notAdmin: false, categories: cats, products: list));
    } catch (e) {
      debugPrint('[Review] load failed: $e');
      _set(_d.copyWith(loaded: true), error: AppError.from(e).localize() + (kDebugMode ? '\n\n$e' : ''));
    }
  }

  /// Returns null on success, or an error text.
  Future<String?> approve(Product p) => _review(p, approve: true);
  Future<String?> reject(Product p, String reason) => _review(p, approve: false, reason: reason);

  Future<String?> _review(Product p, {required bool approve, String reason = ''}) async {
    final admin = _admin;
    if (admin == null) return 'Not signed in as admin';
    _set(_d.copyWith(busy: true));
    try {
      await repo.review(p, approve: approve, adminUid: admin.uid, reason: reason.trim());
      _set(_d.copyWith(busy: false, products: _d.products.where((x) => x.id != p.id).toList()));
      return null;
    } catch (e) {
      _set(_d.copyWith(busy: false));
      return AppError.from(e).localize() + (kDebugMode ? '\n$e' : '');
    }
  }
}
