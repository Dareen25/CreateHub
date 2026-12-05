import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum Section { artists, diy, handmade }

enum SortOption { relevance, priceLow, priceHigh, rating }

/// Matches the team's Firestore `categories` collection:
/// 3 main categories (no parentId) + 12 subcategories (parentId = a main category id).
class DiscoveryConfig {
  static const mainCategoryIds = <String, Section>{
    'artists_art': Section.artists,
    'diy_makers': Section.diy,
    'handmade_gifts': Section.handmade,
  };

  /// Subcategories of artists_art that are artwork types (Artists' Gallery), not supplies.
  /// An artwork's `type` field holds one of these ids.
  static const galleryCategoryIds = <String>{'paintings', 'digital_art', 'sketches'};

  static const _icons = <String, IconData>{
    'art_supplies_tools': Icons.palette_outlined,
    'paintings': Icons.image_outlined,
    'digital_art': Icons.computer_outlined,
    'sketches': Icons.edit_outlined,
    'arduino_kits': Icons.developer_board_outlined,
    'electronics': Icons.memory,
    'hand_tools': Icons.construction,
    'materials': Icons.layers_outlined,
    'accessories': Icons.diamond_outlined,
    'custom_gifts': Icons.card_giftcard,
    'gift_boxes': Icons.redeem,
    'home_decor': Icons.chair_outlined,
  };
  static IconData iconFor(String id) => _icons[id] ?? Icons.category_outlined;
}

/// Reads "en"/"ar" from a map field (`name: {en, ar}`) or from flat fields (`nameEn`, `nameAr`).
String _loc(Map<String, dynamic> m, String mapKey, String lang, String flatKey) {
  final v = m[mapKey];
  if (v is Map && v[lang] != null) return v[lang].toString();
  final f = m[flatKey];
  if (f != null) return f.toString();
  return v is String ? v : '';
}

/// Images can be `imageUrls: [..]`, `imageUrl: [..]` or `imageUrl: ".."`. Empty strings are ignored.
List<String> _images(Map<String, dynamic> m) {
  for (final k in const ['imageUrls', 'imageUrl']) {
    final v = m[k];
    final out = <String>[];
    if (v is List) {
      for (final x in v) {
        if (x is String && x.trim().isNotEmpty) out.add(x);
      }
    } else if (v is String && v.trim().isNotEmpty) {
      out.add(v);
    }
    if (out.isNotEmpty) return out;
  }
  return const [];
}

num _num(Object? v) => v is num ? v : (num.tryParse('$v') ?? 0);

Section? parseSection(Object? v) {
  if (v == null) return null;
  final s = v.toString().toLowerCase().trim();
  final known = DiscoveryConfig.mainCategoryIds[s];
  if (known != null) return known;
  if (s.contains('art')) return Section.artists;
  if (s.contains('diy') || s.contains('maker')) return Section.diy;
  if (s.contains('hand') || s.contains('gift')) return Section.handmade;
  return null;
}

String _artType(Object? t) {
  final s = (t ?? '').toString().toLowerCase().trim();
  switch (s) {
    case 'painting':
      return 'paintings';
    case 'digital':
    case 'digital art':
      return 'digital_art';
    case 'sketch':
      return 'sketches';
    default:
      return s;
  }
}

class ProductCategory extends Equatable {
  const ProductCategory({
    required this.id,
    required this.parentId,
    required this.section,
    required this.nameEn,
    required this.nameAr,
    this.sortOrder = 0,
  });
  final String id;
  final String? parentId;
  final Section section;
  final String nameEn, nameAr;
  final int sortOrder;

  bool get isMain => parentId == null || parentId!.isEmpty;
  bool get isGalleryType => DiscoveryConfig.galleryCategoryIds.contains(id);
  IconData get icon => DiscoveryConfig.iconFor(id);

  @override
  List<Object?> get props => [id, parentId, section, nameEn, nameAr, sortOrder];

  /// Builds categories from Firestore docs. The section of a subcategory comes from its parent.
  static List<ProductCategory> parseAll(Iterable<MapEntry<String, Map<String, dynamic>>> docs) {
    final raw = {for (final e in docs) e.key: e.value};
    Section? sectionOf(String id, [int depth = 0]) {
      final known = DiscoveryConfig.mainCategoryIds[id];
      if (known != null) return known;
      if (depth > 3) return null;
      final parent = raw[id]?['parentId']?.toString();
      if (parent == null || parent.isEmpty) return null;
      return sectionOf(parent, depth + 1);
    }

    final out = <ProductCategory>[];
    for (final e in raw.entries) {
      final m = e.value;
      if (m['isActive'] == false) continue;
      final sec = sectionOf(e.key);
      if (sec == null) continue;
      final p = m['parentId']?.toString();
      final en = _loc(m, 'name', 'en', 'nameEn');
      final ar = _loc(m, 'name', 'ar', 'nameAr');
      out.add(ProductCategory(
        id: e.key,
        parentId: (p == null || p.isEmpty) ? null : p,
        section: sec,
        nameEn: en.isEmpty ? e.key : en,
        nameAr: ar.isEmpty ? (en.isEmpty ? e.key : en) : ar,
        sortOrder: _num(m['sortOrder']).toInt(),
      ));
    }
    out.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return out;
  }
}

class ProductStatus {
  static const draft = 'draft';
  static const pending = 'pending';
  static const published = 'published';
  static const rejected = 'rejected';
}

class Product extends Equatable {
  final String id, sellerId, sellerName, categoryId, nameEn, nameAr, description, rejectionReason;
  final Section section;
  final double price, ratingAvg;
  final int stock, ratingCount, discountPercent;
  final String approvalStatus; // draft | pending | published | rejected
  final bool isActive; // seller can hide a published product by setting this false
  final List<String> imageUrls;
  final List<String> tags;

  const Product({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    required this.categoryId,
    required this.section,
    required this.nameEn,
    required this.nameAr,
    required this.price,
    this.description = '',
    this.rejectionReason = '',
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.stock = 10,
    this.discountPercent = 0,
    this.approvalStatus = ProductStatus.published,
    this.isActive = true,
    this.imageUrls = const [],
    this.tags = const [],
  });

  String? get imageUrl => imageUrls.isEmpty ? null : imageUrls.first;

  /// Only approved + active products show in the catalog.
  bool get visible => approvalStatus == ProductStatus.published && isActive;
  bool get inStock => stock > 0;

  Product copyWith({
    String? id,
    String? sellerName,
    String? categoryId,
    String? nameEn,
    String? nameAr,
    String? description,
    Section? section,
    double? price,
    int? stock,
    int? discountPercent,
    String? approvalStatus,
    bool? isActive,
    List<String>? imageUrls,
  }) =>
      Product(
        id: id ?? this.id,
        sellerId: sellerId,
        sellerName: sellerName ?? this.sellerName,
        categoryId: categoryId ?? this.categoryId,
        section: section ?? this.section,
        nameEn: nameEn ?? this.nameEn,
        nameAr: nameAr ?? this.nameAr,
        description: description ?? this.description,
        rejectionReason: rejectionReason,
        price: price ?? this.price,
        ratingAvg: ratingAvg,
        ratingCount: ratingCount,
        stock: stock ?? this.stock,
        discountPercent: discountPercent ?? this.discountPercent,
        approvalStatus: approvalStatus ?? this.approvalStatus,
        isActive: isActive ?? this.isActive,
        imageUrls: imageUrls ?? this.imageUrls,
        tags: tags,
      );

  @override
  List<Object?> get props => [
        id, sellerId, sellerName, categoryId, nameEn, nameAr, description, section, price, ratingAvg,
        stock, ratingCount, discountPercent, approvalStatus, isActive, imageUrls, rejectionReason,
      ];

  /// Firestore product doc:
  /// name{en,ar}, description (text), price, stock, categoryId, section, sellerId, sellerName,
  /// approvalStatus, isActive, discountPercent, ratingAvg, ratingCount, imageUrl [..]
  factory Product.fromMap(String id, Map<String, dynamic> m, Section section) => Product(
        id: id,
        sellerId: (m['sellerId'] ?? '').toString(),
        sellerName: (m['sellerName'] ?? '').toString(),
        categoryId: (m['categoryId'] ?? '').toString(),
        section: section,
        nameEn: _loc(m, 'name', 'en', 'nameEn'),
        nameAr: _loc(m, 'name', 'ar', 'nameAr'),
        description: _loc(m, 'description', 'en', 'descriptionEn'),
        rejectionReason: (m['rejectionReason'] ?? '').toString(),
        price: _num(m['price']).toDouble(),
        ratingAvg: _num(m['ratingAvg']).toDouble(),
        ratingCount: _num(m['ratingCount']).toInt(),
        stock: _num(m['stock']).toInt(),
        discountPercent: _num(m['discountPercent']).toInt(),
        approvalStatus: (m['approvalStatus'] ?? ProductStatus.draft).toString(),
        isActive: m['isActive'] != false,
        imageUrls: _images(m),
        tags: m['tags'] is List ? List<String>.from((m['tags'] as List).map((e) => '$e')) : const [],
      );

  /// The section comes from the doc's `section` field, or from the category's parent.
  static List<Product> parseAll(Iterable<MapEntry<String, Map<String, dynamic>>> docs, List<ProductCategory> cats) {
    final secOf = {for (final c in cats) c.id: c.section};
    final out = <Product>[];
    for (final e in docs) {
      final sec = parseSection(e.value['section']) ?? secOf[e.value['categoryId']?.toString()];
      if (sec == null) continue;
      out.add(Product.fromMap(e.key, e.value, sec));
    }
    return out;
  }

  Map<String, dynamic> toMap() => {
        'sellerId': sellerId,
        'sellerName': sellerName,
        'categoryId': categoryId,
        'section': section.name,
        'name': {'en': nameEn, 'ar': nameAr},
        'description': description,
        'price': price,
        'ratingAvg': ratingAvg,
        'ratingCount': ratingCount,
        'stock': stock,
        'discountPercent': discountPercent,
        'approvalStatus': approvalStatus,
        'isActive': isActive,
        'imageUrl': imageUrls,
        'tags': tags,
      };
}

class Artwork extends Equatable {
  final String id, titleEn, titleAr, artistId, artistName, type, size, description; // type = a gallery category id
  final double price;
  final bool isActive; // artist can hide an artwork from the gallery
  final List<String> imageUrls;
  const Artwork({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.artistId,
    required this.artistName,
    required this.type,
    required this.price,
    this.size = '',
    this.description = '',
    this.isActive = true,
    this.imageUrls = const [],
  });

  String? get imageUrl => imageUrls.isEmpty ? null : imageUrls.first;

  Artwork copyWith({
    String? id,
    String? artistName,
    String? titleEn,
    String? titleAr,
    String? type,
    String? size,
    String? description,
    double? price,
    bool? isActive,
    List<String>? imageUrls,
  }) =>
      Artwork(
        id: id ?? this.id,
        titleEn: titleEn ?? this.titleEn,
        titleAr: titleAr ?? this.titleAr,
        artistId: artistId,
        artistName: artistName ?? this.artistName,
        type: type ?? this.type,
        price: price ?? this.price,
        size: size ?? this.size,
        description: description ?? this.description,
        isActive: isActive ?? this.isActive,
        imageUrls: imageUrls ?? this.imageUrls,
      );

  @override
  List<Object?> get props => [id, titleEn, titleAr, artistId, artistName, type, size, description, price, isActive, imageUrls];

  /// Firestore artwork doc: titleEn, titleAr, description, artistId, artistName,
  /// type (paintings | digital_art | sketches), price, size, isActive, imageUrl
  factory Artwork.fromMap(String id, Map<String, dynamic> m) => Artwork(
        id: id,
        titleEn: _loc(m, 'title', 'en', 'titleEn'),
        titleAr: _loc(m, 'title', 'ar', 'titleAr'),
        artistId: (m['artistId'] ?? '').toString(),
        artistName: (m['artistName'] ?? '').toString(),
        type: _artType(m['type']),
        price: _num(m['price']).toDouble(),
        size: (m['size'] ?? '').toString(),
        description: _loc(m, 'description', 'en', 'descriptionEn'),
        isActive: m['isActive'] != false,
        imageUrls: _images(m),
      );

  Map<String, dynamic> toMap() => {
        'artistId': artistId,
        'artistName': artistName,
        'type': type,
        'titleEn': titleEn,
        'titleAr': titleAr,
        'description': description,
        'price': price,
        'size': size,
        'isActive': isActive,
        'imageUrl': imageUrls.isEmpty ? '' : imageUrls.first,
        'imageUrls': imageUrls,
      };
}

class ProductFilter {
  String? categoryId;
  double? minPrice, maxPrice;
  double minRating;
  SortOption sort;
  ProductFilter({this.categoryId, this.minPrice, this.maxPrice, this.minRating = 0, this.sort = SortOption.relevance});

  @override
  bool operator ==(Object o) =>
      o is ProductFilter && o.categoryId == categoryId && o.minPrice == minPrice && o.maxPrice == maxPrice && o.minRating == minRating && o.sort == sort;
  @override
  int get hashCode => Object.hash(categoryId, minPrice, maxPrice, minRating, sort);

  ProductFilter copy() => ProductFilter(
      categoryId: categoryId, minPrice: minPrice, maxPrice: maxPrice, minRating: minRating, sort: sort);

  bool get isActive =>
      categoryId != null || minPrice != null || maxPrice != null || minRating > 0 || sort != SortOption.relevance;

  List<Product> apply(Iterable<Product> items) {
    final out = items.where((p) {
      if (categoryId != null && p.categoryId != categoryId) return false;
      if (minPrice != null && p.price < minPrice!) return false;
      if (maxPrice != null && p.price > maxPrice!) return false;
      if (p.ratingAvg < minRating) return false;
      return true;
    }).toList();
    switch (sort) {
      case SortOption.priceLow:
        out.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.priceHigh:
        out.sort((a, b) => b.price.compareTo(a.price));
      case SortOption.rating:
        out.sort((a, b) => b.ratingAvg.compareTo(a.ratingAvg));
      case SortOption.relevance:
        break;
    }
    return out;
  }
}
