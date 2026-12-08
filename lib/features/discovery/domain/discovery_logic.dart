import '../data/discovery_models.dart';

/// The three top-level sections of the marketplace.
enum DiscoverySection {
  artists('artists_art', 'artists'),
  diyMakers('diy_makers', 'diy'),
  handmade('handmade_gifts', 'handmade');

  const DiscoverySection(this.categoryId, this.routeKey);

  /// Used in the URL: `/section/<routeKey>`.
  final String routeKey;

  /// Id of the root document in the `categories` collection.
  final String categoryId;

  /// Maps `products.section` / a root category id to a section.
  static DiscoverySection? fromKey(String? key) {
    final value = (key ?? '').toLowerCase();
    if (value.isEmpty) return null;
    if (value.contains('artist')) return artists;
    if (value.contains('diy') || value.contains('maker')) return diyMakers;
    if (value.contains('hand') || value.contains('gift')) return handmade;
    return null;
  }
}

/// Parent/child lookups over the flat `categories` collection.
class CategoryTree {
  CategoryTree(List<Category> categories)
    : all = categories,
      _byId = {for (final c in categories) c.id: c};

  final List<Category> all;
  final Map<String, Category> _byId;

  Category? byId(String? id) => id == null ? null : _byId[id];

  List<Category> childrenOf(String parentId) {
    final children = all.where((c) => c.parentId == parentId).toList()
      ..sort((a, b) {
        final byOrder = a.sortOrder.compareTo(b.sortOrder);
        return byOrder != 0 ? byOrder : a.id.compareTo(b.id);
      });
    return children;
  }

  /// Subcategories shown under a section.
  List<Category> subcategoriesOf(DiscoverySection section) =>
      childrenOf(section.categoryId);

  /// Walks up `parentId` until a root is reached.
  String? rootIdOf(String? id) {
    var current = id;
    for (var depth = 0; depth < 10 && current != null; depth++) {
      final parent = _byId[current]?.parentId;
      if (parent == null) return current;
      current = parent;
    }
    return current;
  }

  /// [id] plus every category below it.
  Set<String> descendantIdsOf(String id) {
    final result = <String>{id};
    var frontier = <String>[id];
    while (frontier.isNotEmpty) {
      final next = <String>[];
      for (final category in all) {
        final parent = category.parentId;
        if (parent != null &&
            frontier.contains(parent) &&
            result.add(category.id)) {
          next.add(category.id);
        }
      }
      frontier = next;
    }
    return result;
  }

  /// Section of a product: its `section` field, else its category's root.
  DiscoverySection? sectionOf(Product product) =>
      DiscoverySection.fromKey(product.section) ??
      DiscoverySection.fromKey(rootIdOf(product.categoryId));
}

enum ProductSort { featured, priceLow, priceHigh, rating, nameAz }

enum ArtworkSort { featured, priceLow, priceHigh, titleAz }

/// Everything the customer can change on the search/filter screen.
class ProductQuery {
  const ProductQuery({
    this.text = '',
    this.section,
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.inStockOnly = false,
    this.minRating = 0,
    this.sort = ProductSort.featured,
  });

  final String text;
  final DiscoverySection? section;
  final String? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final bool inStockOnly;
  final double minRating;
  final ProductSort sort;

  /// True when a price / stock / rating filter is on (drives the badge).
  bool get hasActiveFilters =>
      minPrice != null || maxPrice != null || inStockOnly || minRating > 0;

  ProductQuery copyWith({
    String? text,
    DiscoverySection? section,
    bool clearSection = false,
    String? categoryId,
    bool clearCategory = false,
    double? minPrice,
    double? maxPrice,
    bool clearPrice = false,
    bool? inStockOnly,
    double? minRating,
    ProductSort? sort,
  }) => ProductQuery(
    text: text ?? this.text,
    section: clearSection ? null : (section ?? this.section),
    categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
    minPrice: clearPrice ? null : (minPrice ?? this.minPrice),
    maxPrice: clearPrice ? null : (maxPrice ?? this.maxPrice),
    inStockOnly: inStockOnly ?? this.inStockOnly,
    minRating: minRating ?? this.minRating,
    sort: sort ?? this.sort,
  );

  /// Same query without price/stock/rating filters (sort is kept).
  ProductQuery withoutFilters() => ProductQuery(
    text: text,
    section: section,
    categoryId: categoryId,
    sort: sort,
  );
}

class ArtworkQuery {
  const ArtworkQuery({
    this.text = '',
    this.type,
    this.sort = ArtworkSort.featured,
  });

  final String text;
  final String? type;
  final ArtworkSort sort;

  ArtworkQuery copyWith({
    String? text,
    String? type,
    bool clearType = false,
    ArtworkSort? sort,
  }) => ArtworkQuery(
    text: text ?? this.text,
    type: clearType ? null : (type ?? this.type),
    sort: sort ?? this.sort,
  );
}

/// Lower-cases and folds Arabic letter variants so "اكريليك" finds "أكريليك".
String normalizeSearch(String input) {
  var out = input.toLowerCase().trim();
  out = out.replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '');
  out = out
      .replaceAll(RegExp('[\u0623\u0625\u0622]'), '\u0627')
      .replaceAll('\u0629', '\u0647')
      .replaceAll('\u0649', '\u064A');
  return out;
}

bool _matchesText(String query, Iterable<String> fields) {
  final tokens = normalizeSearch(query)
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty);
  if (tokens.isEmpty) return true;
  final haystack = normalizeSearch(fields.join(' '));
  return tokens.every(haystack.contains);
}

/// Compares ids like `product2` < `product10`.
int naturalCompare(String a, String b) {
  final pattern = RegExp(r'^(.*?)(\d+)$');
  final ma = pattern.firstMatch(a);
  final mb = pattern.firstMatch(b);
  if (ma != null && mb != null && ma.group(1) == mb.group(1)) {
    final na = int.tryParse(ma.group(2)!) ?? 0;
    final nb = int.tryParse(mb.group(2)!) ?? 0;
    return na.compareTo(nb);
  }
  return a.compareTo(b);
}

/// Search + filter + sort, entirely in memory.
List<Product> applyProductQuery(
  List<Product> products,
  CategoryTree tree,
  ProductQuery query, {
  String languageCode = 'en',
}) {
  final categoryIds = query.categoryId == null
      ? null
      : tree.descendantIdsOf(query.categoryId!);

  final result = products.where((p) {
    if (query.section != null && tree.sectionOf(p) != query.section) {
      return false;
    }
    if (categoryIds != null && !categoryIds.contains(p.categoryId)) {
      return false;
    }
    if (query.minPrice != null && p.effectivePrice < query.minPrice!) {
      return false;
    }
    if (query.maxPrice != null && p.effectivePrice > query.maxPrice!) {
      return false;
    }
    if (query.inStockOnly && !p.inStock) return false;
    if (query.minRating > 0 && p.ratingAvg < query.minRating) return false;
    final category = tree.byId(p.categoryId);
    return _matchesText(query.text, [
      p.name.en,
      p.name.ar,
      p.description.en,
      p.description.ar,
      p.sellerName,
      category?.name.en ?? '',
      category?.name.ar ?? '',
    ]);
  }).toList();

  int tieBreak(Product a, Product b) => naturalCompare(a.id, b.id);

  result.sort((a, b) {
    final int primary;
    switch (query.sort) {
      case ProductSort.featured:
        final byRating = b.ratingAvg.compareTo(a.ratingAvg);
        primary = byRating != 0
            ? byRating
            : b.ratingCount.compareTo(a.ratingCount);
      case ProductSort.priceLow:
        primary = a.effectivePrice.compareTo(b.effectivePrice);
      case ProductSort.priceHigh:
        primary = b.effectivePrice.compareTo(a.effectivePrice);
      case ProductSort.rating:
        primary = b.ratingAvg.compareTo(a.ratingAvg);
      case ProductSort.nameAz:
        primary = a.name
            .of(languageCode)
            .toLowerCase()
            .compareTo(b.name.of(languageCode).toLowerCase());
    }
    return primary != 0 ? primary : tieBreak(a, b);
  });
  return result;
}

List<Artwork> applyArtworkQuery(
  List<Artwork> artworks,
  ArtworkQuery query, {
  String languageCode = 'en',
}) {
  final result = artworks.where((a) {
    if (query.type != null && a.type != query.type) return false;
    return _matchesText(query.text, [
      a.title.en,
      a.title.ar,
      a.artistName,
      a.description.en,
      a.description.ar,
      a.type ?? '',
    ]);
  }).toList();

  result.sort((a, b) {
    final int primary;
    switch (query.sort) {
      case ArtworkSort.featured:
        primary = 0;
      case ArtworkSort.priceLow:
        primary = a.price.compareTo(b.price);
      case ArtworkSort.priceHigh:
        primary = b.price.compareTo(a.price);
      case ArtworkSort.titleAz:
        primary = a.title
            .of(languageCode)
            .toLowerCase()
            .compareTo(b.title.of(languageCode).toLowerCase());
    }
    return primary != 0 ? primary : naturalCompare(a.id, b.id);
  });
  return result;
}

/// Distinct artwork types in first-seen order (e.g. paintings, sketches).
List<String> artworkTypes(List<Artwork> artworks) {
  final seen = <String>{};
  return [
    for (final a in artworks)
      if (a.type != null && seen.add(a.type!)) a.type!,
  ];
}
