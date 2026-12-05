/// Firestore models for the discovery feature.
///
/// Parsing is deliberately forgiving: the collections were filled by hand in
/// the Firebase console, so numbers may be int/double, `imageUrl` may be a
/// string or a list, and names may be a `{ar, en}` map or a plain string.
library;

/// A text that exists in Arabic and English.
class LocalizedText {
  const LocalizedText({this.en = '', this.ar = ''});

  factory LocalizedText.from(Object? raw) {
    if (raw is Map) {
      return LocalizedText(
        en: raw['en']?.toString().trim() ?? '',
        ar: raw['ar']?.toString().trim() ?? '',
      );
    }
    if (raw is String) {
      final value = raw.trim();
      return LocalizedText(en: value, ar: value);
    }
    return const LocalizedText();
  }

  final String en;
  final String ar;

  /// Text for [languageCode], falling back to the other language.
  String of(String languageCode) {
    if (languageCode == 'ar') return ar.isNotEmpty ? ar : en;
    return en.isNotEmpty ? en : ar;
  }
}

double _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

int _toInt(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? 0;
}

String? _toStr(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

List<String> _toUrls(Object? value) {
  if (value is Iterable) {
    return [
      for (final item in value)
        if (item != null && item.toString().trim().isNotEmpty)
          item.toString().trim(),
    ];
  }
  final single = _toStr(value);
  return single == null ? const [] : [single];
}

class Category {
  const Category({
    required this.id,
    required this.name,
    this.description = const LocalizedText(),
    this.imageUrl,
    this.parentId,
    this.sortOrder = 0,
    this.isActive = true,
  });

  factory Category.fromMap(String id, Map<String, dynamic> map) => Category(
    id: id,
    name: LocalizedText.from(map['name']),
    description: LocalizedText.from(map['description']),
    imageUrl: _toUrls(map['imageUrl']).firstOrNull,
    parentId: _toStr(map['parentId']),
    sortOrder: _toInt(map['sortOrder']),
    isActive: map['isActive'] != false,
  );

  final String id;
  final LocalizedText name;
  final LocalizedText description;
  final String? imageUrl;
  final String? parentId;
  final int sortOrder;
  final bool isActive;

  bool get isRoot => parentId == null;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    this.description = const LocalizedText(),
    this.price = 0,
    this.discountPrice = 0,
    this.imageUrls = const [],
    this.section,
    this.categoryId,
    this.sellerId,
    this.sellerName = '',
    this.stock = 0,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.isActive = true,
    this.approvalStatus,
  });

  factory Product.fromMap(String id, Map<String, dynamic> map) => Product(
    id: id,
    name: LocalizedText.from(map['name']),
    description: LocalizedText.from(map['description']),
    price: _toDouble(map['price']),
    discountPrice: _toDouble(map['discountPrice']),
    imageUrls: _toUrls(map['imageUrl']),
    section: _toStr(map['section']),
    categoryId: _toStr(map['categoryId']),
    sellerId: _toStr(map['sellerId']),
    sellerName: _toStr(map['sellerName']) ?? '',
    stock: _toInt(map['stock']),
    ratingAvg: _toDouble(map['ratingAvg']),
    ratingCount: _toInt(map['ratingCount']),
    isActive: map['isActive'] != false,
    approvalStatus: _toStr(map['approvalStatus']),
  );

  final String id;
  final LocalizedText name;
  final LocalizedText description;
  final double price;
  final double discountPrice;
  final List<String> imageUrls;
  final String? section;
  final String? categoryId;
  final String? sellerId;
  final String sellerName;
  final int stock;
  final double ratingAvg;
  final int ratingCount;
  final bool isActive;
  final String? approvalStatus;

  String? get mainImage => imageUrls.firstOrNull;
  bool get inStock => stock > 0;
  bool get hasDiscount => discountPrice > 0 && discountPrice < price;

  /// Discount as a whole percent (for the "-15%" badge); 0 if none.
  int get discountPercent =>
      hasDiscount ? ((1 - discountPrice / price) * 100).round() : 0;

  /// What the customer actually pays.
  double get effectivePrice => hasDiscount ? discountPrice : price;

  /// Only active, approved listings are shown to customers.
  bool get isVisible =>
      isActive &&
      (approvalStatus == null ||
          approvalStatus == 'published' ||
          approvalStatus == 'approved');
}

class Artwork {
  const Artwork({
    required this.id,
    required this.title,
    this.description = const LocalizedText(),
    this.imageUrl,
    this.price = 0,
    this.size = '',
    this.type,
    this.artistId,
    this.artistName = '',
    this.isActive = true,
  });

  factory Artwork.fromMap(String id, Map<String, dynamic> map) => Artwork(
    id: id,
    title: LocalizedText(
      en: _toStr(map['titleEn']) ?? '',
      ar: _toStr(map['titleAr']) ?? '',
    ),
    description: LocalizedText.from(map['description']),
    imageUrl: _toUrls(map['imageUrl']).firstOrNull,
    price: _toDouble(map['price']),
    size: _toStr(map['size']) ?? '',
    type: _toStr(map['type']),
    artistId: _toStr(map['artistId']),
    artistName: _toStr(map['artistName']) ?? '',
    isActive: map['isActive'] != false,
  );

  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final String? imageUrl;
  final double price;
  final String size;
  final String? type;
  final String? artistId;
  final String artistName;
  final bool isActive;
}
