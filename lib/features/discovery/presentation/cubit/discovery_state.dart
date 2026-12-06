import 'package:equatable/equatable.dart';

import '../../data/discovery_models.dart';
import '../../domain/discovery_logic.dart';

enum DiscoveryStatus { initial, loading, success, failure }

class DiscoveryState extends Equatable {
  DiscoveryState({
    this.status = DiscoveryStatus.initial,
    this.categories = const [],
    this.products = const [],
    this.artworks = const [],
    this.errorCode,
  });

  final DiscoveryStatus status;
  final List<Category> categories;
  final List<Product> products;
  final List<Artwork> artworks;
  final String? errorCode;

  late final CategoryTree tree = CategoryTree(categories);

  bool get isLoading => status == DiscoveryStatus.loading;
  bool get hasData =>
      categories.isNotEmpty || products.isNotEmpty || artworks.isNotEmpty;

  DiscoveryState copyWith({
    DiscoveryStatus? status,
    List<Category>? categories,
    List<Product>? products,
    List<Artwork>? artworks,
    String? errorCode,
    bool clearError = false,
  }) => DiscoveryState(
    status: status ?? this.status,
    categories: categories ?? this.categories,
    products: products ?? this.products,
    artworks: artworks ?? this.artworks,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
  );

  @override
  List<Object?> get props => [
    status,
    categories,
    products,
    artworks,
    errorCode,
  ];
}
