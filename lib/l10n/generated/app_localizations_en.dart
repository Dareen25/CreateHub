// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CreateHub';

  @override
  String get notifications => 'Notifications';

  @override
  String get searchHint => 'Search products, artists, tools…';

  @override
  String get filters => 'Filters';

  @override
  String get heroTitle => 'Good tools\nBrighter ideas';

  @override
  String get heroDescription => 'Everything for creative minds';

  @override
  String get shopNow => 'Shop now';

  @override
  String get exploreCreateHub => 'Explore CreateHub';

  @override
  String get artists => 'Artists';

  @override
  String get artistsSubtitle => 'Supplies & gallery';

  @override
  String get diyMakers => 'DIY & Makers';

  @override
  String get diyMakersSubtitle => 'Tools & kits';

  @override
  String get handmade => 'Handmade';

  @override
  String get handmadeSubtitle => 'Gifts & home';

  @override
  String get popularCategories => 'Popular categories';

  @override
  String get seeAll => 'See all';

  @override
  String get paints => 'Paints';

  @override
  String get brushes => 'Brushes';

  @override
  String get canvases => 'Canvases';

  @override
  String get wood => 'Wood';

  @override
  String get plants => 'Plants';

  @override
  String get featuredProducts => 'Featured products';

  @override
  String get catalogPlaceholder =>
      'Product listings will appear here when the catalog is connected.';

  @override
  String get home => 'Home';

  @override
  String get search => 'Search';

  @override
  String get cart => 'Cart';

  @override
  String get profile => 'Profile';

  @override
  String get searchPlaceholderMessage =>
      'Find creative products, artists, and maker tools here.';

  @override
  String get cartPlaceholderMessage =>
      'Items you add to your cart will appear here.';

  @override
  String get profilePlaceholderMessage =>
      'Your account details, orders, and saved items will appear here.';

  @override
  String get favorites => 'Favorites';

  @override
  String savedProducts(int count) {
    return '$count saved';
  }

  @override
  String get allCategories => 'All';

  @override
  String get artSupplies => 'Art Supplies';

  @override
  String get artworks => 'Artworks';

  @override
  String get emptyFavorites => 'Nothing here yet';

  @override
  String get emptyFavoritesCategory => 'No favorites in this category';

  @override
  String get moveToCart => 'Move to Cart';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String productSeller(String name) {
    return 'by $name';
  }

  @override
  String productPrice(String price) {
    return 'EGP $price';
  }
}
