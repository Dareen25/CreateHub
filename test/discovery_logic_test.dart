import 'package:createhub/features/discovery/data/discovery_models.dart';
import 'package:createhub/features/discovery/domain/discovery_logic.dart';
import 'package:flutter_test/flutter_test.dart';

Category cat(
  String id,
  String en,
  String ar, {
  String? parent,
  int order = 0,
}) => Category.fromMap(id, {
  'name': {'en': en, 'ar': ar},
  'parentId': parent,
  'sortOrder': order,
  'isActive': true,
});

Product prod(
  String id,
  String en,
  String ar,
  num price, {
  String? section,
  String? categoryId,
  int stock = 5,
  num rating = 0,
  num discount = 0,
  String status = 'published',
}) => Product.fromMap(id, {
  'name': {'en': en, 'ar': ar},
  'price': price,
  'discountPrice': discount,
  'section': section,
  'categoryId': categoryId,
  'stock': stock,
  'ratingAvg': rating,
  'ratingCount': rating > 0 ? 3 : 0,
  'sellerName': 'Nile Studio',
  'imageUrl': [''],
  'isActive': true,
  'approvalStatus': status,
});

void main() {
  final tree = CategoryTree([
    cat('artists_art', 'Artists', 'الفنانون'),
    cat('diy_makers', 'DIY', 'صنّاع'),
    cat('handmade_gifts', 'Handmade', 'يدوي'),
    cat('materials', 'Materials', 'خامات', parent: 'artists_art', order: 2),
    cat('paintings', 'Paintings', 'لوحات', parent: 'artists_art', order: 1),
    cat('electronics', 'Electronics', 'إلكترونيات', parent: 'diy_makers'),
    cat('gift_boxes', 'Gift boxes', 'صناديق هدايا', parent: 'handmade_gifts'),
  ]);

  final products = [
    prod(
      'product1',
      'Gouache Paint Set',
      'طقم ألوان جواش',
      420,
      section: 'artists',
      categoryId: 'materials',
      rating: 4.5,
    ),
    prod(
      'product2',
      'Arduino Kit',
      'مجموعة أردوينو',
      900,
      section: 'diy',
      categoryId: 'electronics',
      stock: 0,
    ),
    prod(
      'product10',
      'Gift Box',
      'صندوق هدية',
      250,
      categoryId: 'gift_boxes',
      discount: 200,
      rating: 3,
    ),
  ];

  test('images and price parsing tolerate bad data', () {
    expect(products.first.mainImage, isNull);
    expect(products.first.price, equals(420.0));
    final artwork = Artwork.fromMap('a1', {'imageUrl': '', 'price': 1450});
    expect(artwork.imageUrl, isNull);
    expect(artwork.price, equals(1450.0));
  });

  test('discount percent and section route keys', () {
    expect(products[2].discountPercent, equals(20));
    expect(products[0].discountPercent, equals(0));
    expect(DiscoverySection.fromKey('diy'), equals(DiscoverySection.diyMakers));
    expect(DiscoverySection.handmade.routeKey, equals('handmade'));
    for (final section in DiscoverySection.values) {
      expect(DiscoverySection.fromKey(section.routeKey), equals(section));
    }
  });

  test('unpublished or inactive products are hidden', () {
    expect(prod('p', 'x', 'x', 1, status: 'pending').isVisible, isFalse);
    expect(products.first.isVisible, isTrue);
  });

  test('tree: subcategories sorted, descendants, root lookup', () {
    final subs = tree.subcategoriesOf(DiscoverySection.artists);
    expect(subs.map((c) => c.id).toList(), equals(['paintings', 'materials']));
    expect(tree.rootIdOf('materials'), equals('artists_art'));
    expect(tree.descendantIdsOf('artists_art').contains('paintings'), isTrue);
  });

  test('section falls back to category root when section is missing', () {
    expect(tree.sectionOf(products[2]), equals(DiscoverySection.handmade));
    expect(tree.sectionOf(products[0]), equals(DiscoverySection.artists));
  });

  test('filter by section and category', () {
    final inDiy = applyProductQuery(
      products,
      tree,
      const ProductQuery(section: DiscoverySection.diyMakers),
    );
    expect(inDiy.map((p) => p.id).toList(), equals(['product2']));

    final inArtists = applyProductQuery(
      products,
      tree,
      const ProductQuery(categoryId: 'artists_art'),
    );
    expect(inArtists.map((p) => p.id).toList(), equals(['product1']));
  });

  test('search works in English, Arabic and by seller', () {
    List<String> ids(String q) => applyProductQuery(
      products,
      tree,
      ProductQuery(text: q),
    ).map((p) => p.id).toList();
    expect(ids('gouache'), equals(['product1']));
    expect(ids('جواش'), equals(['product1']));
    expect(ids('اردوينو'), equals(['product2'])); // أ folded to ا
    expect(ids('nile').length, equals(3));
    expect(ids('zzz'), equals(<String>[]));
  });

  test('price filter uses the discounted price', () {
    final cheap = applyProductQuery(
      products,
      tree,
      const ProductQuery(maxPrice: 210),
    );
    expect(cheap.map((p) => p.id).toList(), equals(['product10']));
  });

  test('in-stock and rating filters', () {
    expect(
      applyProductQuery(
        products,
        tree,
        const ProductQuery(inStockOnly: true),
      ).length,
      equals(2),
    );
    expect(
      applyProductQuery(
        products,
        tree,
        const ProductQuery(minRating: 4),
      ).map((p) => p.id).toList(),
      equals(['product1']),
    );
  });

  test('sorting', () {
    List<String> ids(ProductSort s) => applyProductQuery(
      products,
      tree,
      ProductQuery(sort: s),
    ).map((p) => p.id).toList();
    expect(
      ids(ProductSort.priceLow),
      equals(['product10', 'product1', 'product2']),
    );
    expect(
      ids(ProductSort.priceHigh),
      equals(['product2', 'product1', 'product10']),
    );
    expect(ids(ProductSort.featured).first, equals('product1'));
    expect(naturalCompare('product2', 'product10') < 0, isTrue);
  });

  test('artwork filter by type and search', () {
    final artworks = [
      Artwork.fromMap('artwork1', {
        'titleEn': 'felucca sunset',
        'titleAr': 'فلوكة عند الغروب',
        'artistName': 'Sara Ahmed',
        'type': 'paintings',
        'price': 1450,
      }),
      Artwork.fromMap('artwork2', {
        'titleEn': 'Cairo ink',
        'titleAr': 'حبر القاهرة',
        'artistName': 'Omar',
        'type': 'sketches',
        'price': 300,
      }),
    ];
    expect(artworkTypes(artworks), equals(['paintings', 'sketches']));
    expect(
      applyArtworkQuery(artworks, const ArtworkQuery(type: 'sketches')).length,
      equals(1),
    );
    expect(
      applyArtworkQuery(artworks, const ArtworkQuery(text: 'sara')).first.id,
      equals('artwork1'),
    );
    expect(
      applyArtworkQuery(
        artworks,
        const ArtworkQuery(sort: ArtworkSort.priceLow),
      ).first.id,
      equals('artwork2'),
    );
  });
}
