import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'CreateHub'**
  String get appTitle;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search products, artists, tools…'**
  String get searchHint;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'Good tools\nBrighter ideas'**
  String get heroTitle;

  /// No description provided for @heroDescription.
  ///
  /// In en, this message translates to:
  /// **'Everything for creative minds'**
  String get heroDescription;

  /// No description provided for @shopNow.
  ///
  /// In en, this message translates to:
  /// **'Shop now'**
  String get shopNow;

  /// No description provided for @exploreCreateHub.
  ///
  /// In en, this message translates to:
  /// **'Explore CreateHub'**
  String get exploreCreateHub;

  /// No description provided for @artists.
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get artists;

  /// No description provided for @artistsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Supplies & gallery'**
  String get artistsSubtitle;

  /// No description provided for @diyMakers.
  ///
  /// In en, this message translates to:
  /// **'DIY & Makers'**
  String get diyMakers;

  /// No description provided for @diyMakersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tools & kits'**
  String get diyMakersSubtitle;

  /// No description provided for @handmade.
  ///
  /// In en, this message translates to:
  /// **'Handmade'**
  String get handmade;

  /// No description provided for @handmadeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gifts & home'**
  String get handmadeSubtitle;

  /// No description provided for @popularCategories.
  ///
  /// In en, this message translates to:
  /// **'Popular categories'**
  String get popularCategories;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @paints.
  ///
  /// In en, this message translates to:
  /// **'Paints'**
  String get paints;

  /// No description provided for @brushes.
  ///
  /// In en, this message translates to:
  /// **'Brushes'**
  String get brushes;

  /// No description provided for @canvases.
  ///
  /// In en, this message translates to:
  /// **'Canvases'**
  String get canvases;

  /// No description provided for @wood.
  ///
  /// In en, this message translates to:
  /// **'Wood'**
  String get wood;

  /// No description provided for @plants.
  ///
  /// In en, this message translates to:
  /// **'Plants'**
  String get plants;

  /// No description provided for @featuredProducts.
  ///
  /// In en, this message translates to:
  /// **'Featured products'**
  String get featuredProducts;

  /// No description provided for @catalogPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Product listings will appear here when the catalog is connected.'**
  String get catalogPlaceholder;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @searchPlaceholderMessage.
  ///
  /// In en, this message translates to:
  /// **'Find creative products, artists, and maker tools here.'**
  String get searchPlaceholderMessage;

  /// No description provided for @cartPlaceholderMessage.
  ///
  /// In en, this message translates to:
  /// **'Items you add to your cart will appear here.'**
  String get cartPlaceholderMessage;

  /// No description provided for @profilePlaceholderMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account details, orders, and saved items will appear here.'**
  String get profilePlaceholderMessage;

  /// No description provided for @chatbotTitle.
  ///
  /// In en, this message translates to:
  /// **'CreateHub AI'**
  String get chatbotTitle;

  /// No description provided for @chatbotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Creative & Order Assistant'**
  String get chatbotSubtitle;

  /// No description provided for @chatbotWelcome.
  ///
  /// In en, this message translates to:
  /// **'Ahlan! Looking for art supplies, a beginner DIY kit, or a handmade gift in Egypt? Ask me anything.'**
  String get chatbotWelcome;

  /// No description provided for @chatbotHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about supplies, gifts, or orders...'**
  String get chatbotHint;

  /// No description provided for @chatbotGiftSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Gift ideas under EGP 500'**
  String get chatbotGiftSuggestion;

  /// No description provided for @chatbotOrderSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Track my last order'**
  String get chatbotOrderSuggestion;

  /// No description provided for @chatbotError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get chatbotError;

  /// No description provided for @chatbotSend.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get chatbotSend;

  /// No description provided for @chatbotTyping.
  ///
  /// In en, this message translates to:
  /// **'Assistant is typing'**
  String get chatbotTyping;

  /// No description provided for @chatbotAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get chatbotAddToCart;

  /// No description provided for @chatbotOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get chatbotOutOfStock;

  /// No description provided for @chatbotArtSupplies.
  ///
  /// In en, this message translates to:
  /// **'Art Supplies'**
  String get chatbotArtSupplies;

  /// No description provided for @chatbotArtworks.
  ///
  /// In en, this message translates to:
  /// **'Artworks'**
  String get chatbotArtworks;

  /// No description provided for @chatbotDiyMakers.
  ///
  /// In en, this message translates to:
  /// **'DIY & Makers'**
  String get chatbotDiyMakers;

  /// No description provided for @chatbotHandmade.
  ///
  /// In en, this message translates to:
  /// **'Handmade & Gifts'**
  String get chatbotHandmade;

  /// No description provided for @chatbotPrice.
  ///
  /// In en, this message translates to:
  /// **'EGP {price}'**
  String chatbotPrice(String price);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
