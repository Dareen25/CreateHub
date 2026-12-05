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
  String get chatbotTitle => 'CreateHub AI';

  @override
  String get chatbotSubtitle => 'Creative & Order Assistant';

  @override
  String get chatbotWelcome =>
      'Ahlan! Looking for art supplies, a beginner DIY kit, or a handmade gift in Egypt? Ask me anything.';

  @override
  String get chatbotHint => 'Ask about supplies, gifts, or orders...';

  @override
  String get chatbotGiftSuggestion => 'Gift ideas under EGP 500';

  @override
  String get chatbotOrderSuggestion => 'Track my last order';

  @override
  String get chatbotError => 'Something went wrong. Please try again.';

  @override
  String get chatbotSend => 'Send message';

  @override
  String get chatbotTyping => 'Assistant is typing';

  @override
  String get chatbotAddToCart => 'Add to cart';

  @override
  String get chatbotOutOfStock => 'Out of stock';

  @override
  String get chatbotArtSupplies => 'Art Supplies';

  @override
  String get chatbotArtworks => 'Artworks';

  @override
  String get chatbotDiyMakers => 'DIY & Makers';

  @override
  String get chatbotHandmade => 'Handmade & Gifts';

  @override
  String chatbotPrice(String price) {
    return 'EGP $price';
  }
}
