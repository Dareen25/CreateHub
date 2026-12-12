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

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join the CreateHub creative community.'**
  String get registerSubtitle;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we’ll send you a reset link.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @registerAction.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerAction;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @sendResetEmail.
  ///
  /// In en, this message translates to:
  /// **'Send reset email'**
  String get sendResetEmail;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToLogin;

  /// No description provided for @noAccountRegister.
  ///
  /// In en, this message translates to:
  /// **'New to CreateHub? Create an account'**
  String get noAccountRegister;

  /// No description provided for @haveAccountLogin.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccountLogin;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get passwordRequired;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get authInvalidCredentials;

  /// No description provided for @authUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled. Contact support.'**
  String get authUserDisabled;

  /// No description provided for @authUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account was found for that email.'**
  String get authUserNotFound;

  /// No description provided for @authEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists for that email.'**
  String get authEmailInUse;

  /// No description provided for @authTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait and try again.'**
  String get authTooManyRequests;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Connection problem. Check your internet and try again.'**
  String get authNetworkError;

  /// No description provided for @authGenericError.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t complete that request. Please try again.'**
  String get authGenericError;

  /// No description provided for @firebaseNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Authentication is not connected yet. Complete the Firebase setup steps in FIREBASE_SETUP.md.'**
  String get firebaseNotConfigured;

  /// No description provided for @resetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'If an account uses this email, a password reset link has been sent.'**
  String get resetEmailSent;

  /// No description provided for @splashMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Egypt Marketplace'**
  String get splashMarketplace;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Create • Build • Inspire'**
  String get splashTagline;

  /// No description provided for @splashFooter.
  ///
  /// In en, this message translates to:
  /// **'Connecting Egyptian makers & artists'**
  String get splashFooter;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Discover Art Supplies, DIY Kits & Handmade Gifts'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Description.
  ///
  /// In en, this message translates to:
  /// **'Browse curated pigments, electronics maker kits, and one-of-a-kind crafts from creators across Egypt.'**
  String get onboarding1Description;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Support Local Artists & Customize Your Own Creations'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Description.
  ///
  /// In en, this message translates to:
  /// **'Order original artworks directly from Egyptian studios or personalize gifts with custom colors, engraving, and notes.'**
  String get onboarding2Description;

  /// No description provided for @myCart.
  ///
  /// In en, this message translates to:
  /// **'My Cart'**
  String get myCart;

  /// No description provided for @cartItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String cartItemsCount(int count);

  /// No description provided for @clearCart.
  ///
  /// In en, this message translates to:
  /// **'Clear cart'**
  String get clearCart;

  /// No description provided for @clearCartConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear cart?'**
  String get clearCartConfirmTitle;

  /// No description provided for @clearCartConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove all items from your cart?'**
  String get clearCartConfirmMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @artistsGallery.
  ///
  /// In en, this message translates to:
  /// **'Artists’ Gallery'**
  String get artistsGallery;

  /// No description provided for @galleryHint.
  ///
  /// In en, this message translates to:
  /// **'Search artworks or artists…'**
  String get galleryHint;

  /// No description provided for @allLabel.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allLabel;

  /// No description provided for @productsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productsTitle;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get noResults;

  /// No description provided for @noResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try another keyword or clear the filters.'**
  String get noResultsHint;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @discoveryLoadError.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load the catalog. Check your connection and try again.'**
  String get discoveryLoadError;

  /// No description provided for @discoveryPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'The catalog can’t be read yet. Check the Firestore security rules.'**
  String get discoveryPermissionDenied;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @sortFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get sortFeatured;

  /// No description provided for @sortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get sortPriceLow;

  /// No description provided for @sortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get sortPriceHigh;

  /// No description provided for @sortRating.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get sortRating;

  /// No description provided for @sortNameAz.
  ///
  /// In en, this message translates to:
  /// **'Name A–Z'**
  String get sortNameAz;

  /// No description provided for @priceRange.
  ///
  /// In en, this message translates to:
  /// **'Price range'**
  String get priceRange;

  /// No description provided for @minPrice.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get minPrice;

  /// No description provided for @maxPrice.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get maxPrice;

  /// No description provided for @inStockOnly.
  ///
  /// In en, this message translates to:
  /// **'In stock only'**
  String get inStockOnly;

  /// No description provided for @minRating.
  ///
  /// In en, this message translates to:
  /// **'Minimum rating'**
  String get minRating;

  /// No description provided for @anyRating.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get anyRating;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyFilters;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetFilters;

  /// No description provided for @currencyEgp.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currencyEgp;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @bySeller.
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String bySeller(String name);

  /// No description provided for @byArtist.
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String byArtist(String name);

  /// No description provided for @promoCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter promo code'**
  String get promoCodeHint;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @promoWithCode.
  ///
  /// In en, this message translates to:
  /// **'Promo ({code})'**
  String promoWithCode(String code);

  /// No description provided for @deliveryCairo.
  ///
  /// In en, this message translates to:
  /// **'Delivery (Cairo)'**
  String get deliveryCairo;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @emptyCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get emptyCartTitle;

  /// No description provided for @restoreSampleItems.
  ///
  /// In en, this message translates to:
  /// **'Load sample items'**
  String get restoreSampleItems;

  /// No description provided for @addedToCart.
  ///
  /// In en, this message translates to:
  /// **'Added to your cart'**
  String get addedToCart;

  /// No description provided for @orderFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t place the order. Please try again.'**
  String get orderFailed;

  /// No description provided for @signInToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Sign in to place your order.'**
  String get signInToCheckout;

  /// No description provided for @promoAppliedMessage.
  ///
  /// In en, this message translates to:
  /// **'Promo code {code} applied ({percent}% off).'**
  String promoAppliedMessage(String code, int percent);

  /// No description provided for @promoInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'Invalid promo code.'**
  String get promoInvalidMessage;

  /// No description provided for @promoClearedMessage.
  ///
  /// In en, this message translates to:
  /// **'Promo code removed.'**
  String get promoClearedMessage;

  /// No description provided for @checkoutSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Ready!'**
  String get checkoutSuccessTitle;

  /// No description provided for @checkoutSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your total is {total}. Full checkout will be connected soon.'**
  String checkoutSuccessMessage(String total);

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCount(int count);

  /// No description provided for @artworkSize.
  ///
  /// In en, this message translates to:
  /// **'Size: {size}'**
  String artworkSize(String size);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @subcategories.
  ///
  /// In en, this message translates to:
  /// **'Subcategories'**
  String get subcategories;

  /// No description provided for @heroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Curated supplies & local art across Egypt.'**
  String get heroSubtitle;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @featuredCreations.
  ///
  /// In en, this message translates to:
  /// **'Featured Creations'**
  String get featuredCreations;

  /// No description provided for @artistsCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Artists & Art Supplies'**
  String get artistsCardTitle;

  /// No description provided for @artistsCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paints, Canvases & Local Gallery'**
  String get artistsCardSubtitle;

  /// No description provided for @diyCardTitle.
  ///
  /// In en, this message translates to:
  /// **'DIY & Makers'**
  String get diyCardTitle;

  /// No description provided for @diyCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tools & Kits'**
  String get diyCardSubtitle;

  /// No description provided for @handmadeCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Handmade & Gifts'**
  String get handmadeCardTitle;

  /// No description provided for @handmadeCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Pieces'**
  String get handmadeCardSubtitle;

  /// No description provided for @navArtists.
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get navArtists;

  /// No description provided for @navDiy.
  ///
  /// In en, this message translates to:
  /// **'DIY'**
  String get navDiy;

  /// No description provided for @navHandmade.
  ///
  /// In en, this message translates to:
  /// **'Handmade'**
  String get navHandmade;

  /// No description provided for @artistsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Studio-grade pigments, brushes, and original Egyptian artworks.'**
  String get artistsPageSubtitle;

  /// No description provided for @artistsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search art supplies, brushes, paints…'**
  String get artistsSearchHint;

  /// No description provided for @artistsBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse Supplies'**
  String get artistsBrowse;

  /// No description provided for @artistsGrid.
  ///
  /// In en, this message translates to:
  /// **'Popular Supplies'**
  String get artistsGrid;

  /// No description provided for @diyPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tools, materials and kits for your ideas.'**
  String get diyPageSubtitle;

  /// No description provided for @diySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tools, DIY kits, wood…'**
  String get diySearchHint;

  /// No description provided for @diyBrowse.
  ///
  /// In en, this message translates to:
  /// **'Shop by Category'**
  String get diyBrowse;

  /// No description provided for @diyGrid.
  ///
  /// In en, this message translates to:
  /// **'Featured Kits & Tools'**
  String get diyGrid;

  /// No description provided for @handmadePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unique pieces for you and your loved ones.'**
  String get handmadePageSubtitle;

  /// No description provided for @handmadeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search handmade gifts, ceramics…'**
  String get handmadeSearchHint;

  /// No description provided for @handmadeBrowse.
  ///
  /// In en, this message translates to:
  /// **'Explore Gifts'**
  String get handmadeBrowse;

  /// No description provided for @handmadeGrid.
  ///
  /// In en, this message translates to:
  /// **'Curated Handmade'**
  String get handmadeGrid;

  /// No description provided for @tabArtSupplies.
  ///
  /// In en, this message translates to:
  /// **'Art Supplies'**
  String get tabArtSupplies;

  /// No description provided for @gallerySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover and support amazing artists.'**
  String get gallerySubtitle;

  /// No description provided for @moreLabel.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreLabel;

  /// No description provided for @addToCartTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCartTooltip;

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addToFavorites;

  /// No description provided for @aiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI assistant'**
  String get aiAssistant;

  /// No description provided for @chatbotTitle.
  ///
  /// In en, this message translates to:
  /// **'CreateHub AI'**
  String get chatbotTitle;

  /// No description provided for @chatbotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Creative Shopping Assistant'**
  String get chatbotSubtitle;

  /// No description provided for @chatbotWelcome.
  ///
  /// In en, this message translates to:
  /// **'Ahlan! Looking for art supplies, DIY tools, or handmade gifts? Let me help you find the right products!'**
  String get chatbotWelcome;

  /// No description provided for @chatbotHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about products or gifts...'**
  String get chatbotHint;

  /// No description provided for @chatbotGiftSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Gifts under EGP 500'**
  String get chatbotGiftSuggestion;

  /// No description provided for @chatbotArtSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Art supplies for beginners'**
  String get chatbotArtSuggestion;

  /// No description provided for @chatbotDiySuggestion.
  ///
  /// In en, this message translates to:
  /// **'DIY project supplies'**
  String get chatbotDiySuggestion;

  /// No description provided for @chatbotHandmadeSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Handmade gifts'**
  String get chatbotHandmadeSuggestion;

  /// No description provided for @chatbotBudgetSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Budget-friendly products'**
  String get chatbotBudgetSuggestion;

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

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @deliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get deliveryAddress;

  /// No description provided for @governorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get governorate;

  /// No description provided for @cityDistrict.
  ///
  /// In en, this message translates to:
  /// **'City / District'**
  String get cityDistrict;

  /// No description provided for @cityDistrictHint.
  ///
  /// In en, this message translates to:
  /// **'Maadi'**
  String get cityDistrictHint;

  /// No description provided for @streetBuilding.
  ///
  /// In en, this message translates to:
  /// **'Street & Building'**
  String get streetBuilding;

  /// No description provided for @streetBuildingHint.
  ///
  /// In en, this message translates to:
  /// **'14 Road 9, Apt 6'**
  String get streetBuildingHint;

  /// No description provided for @egyptianPhone.
  ///
  /// In en, this message translates to:
  /// **'Egyptian Phone'**
  String get egyptianPhone;

  /// No description provided for @egyptianPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'010 1234 5678'**
  String get egyptianPhoneHint;

  /// No description provided for @govCairo.
  ///
  /// In en, this message translates to:
  /// **'Cairo'**
  String get govCairo;

  /// No description provided for @govGiza.
  ///
  /// In en, this message translates to:
  /// **'Giza'**
  String get govGiza;

  /// No description provided for @govAlexandria.
  ///
  /// In en, this message translates to:
  /// **'Alexandria'**
  String get govAlexandria;

  /// No description provided for @deliveryMethod.
  ///
  /// In en, this message translates to:
  /// **'Delivery Method'**
  String get deliveryMethod;

  /// No description provided for @standardDelivery.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standardDelivery;

  /// No description provided for @standardDeliverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'2–3 business days'**
  String get standardDeliverySubtitle;

  /// No description provided for @expressDelivery.
  ///
  /// In en, this message translates to:
  /// **'Express'**
  String get expressDelivery;

  /// No description provided for @expressDeliverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Next-day courier'**
  String get expressDeliverySubtitle;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @cashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery'**
  String get cashOnDelivery;

  /// No description provided for @cashOnDeliverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay at your doorstep'**
  String get cashOnDeliverySubtitle;

  /// No description provided for @creditDebitCard.
  ///
  /// In en, this message translates to:
  /// **'Credit / Debit Card'**
  String get creditDebitCard;

  /// No description provided for @creditDebitCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visa, Mastercard, Meeza'**
  String get creditDebitCardSubtitle;

  /// No description provided for @mobileWallet.
  ///
  /// In en, this message translates to:
  /// **'Mobile Wallet'**
  String get mobileWallet;

  /// No description provided for @mobileWalletSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Vodafone Cash / InstaPay'**
  String get mobileWalletSubtitle;

  /// No description provided for @orderTotalWithCount.
  ///
  /// In en, this message translates to:
  /// **'Order Total ({count, plural, =1{1 item} other{{count} items}})'**
  String orderTotalWithCount(int count);

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @artSupplies.
  ///
  /// In en, this message translates to:
  /// **'Art Supplies'**
  String get artSupplies;

  /// No description provided for @artworks.
  ///
  /// In en, this message translates to:
  /// **'Artworks'**
  String get artworks;

  /// No description provided for @emptyFavorites.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t saved any products yet.'**
  String get emptyFavorites;

  /// No description provided for @emptyFavoritesCategory.
  ///
  /// In en, this message translates to:
  /// **'No saved products in this category.'**
  String get emptyFavoritesCategory;

  /// No description provided for @moveToCart.
  ///
  /// In en, this message translates to:
  /// **'Move to cart'**
  String get moveToCart;

  /// No description provided for @favoritesError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get favoritesError;

  /// No description provided for @savedProducts.
  ///
  /// In en, this message translates to:
  /// **'{count} saved'**
  String savedProducts(int count);

  /// No description provided for @promoAppliedBadge.
  ///
  /// In en, this message translates to:
  /// **'Promo applied'**
  String get promoAppliedBadge;

  /// No description provided for @placeOrderWithTotal.
  ///
  /// In en, this message translates to:
  /// **'Place Order • {total}'**
  String placeOrderWithTotal(String total);

  /// No description provided for @productSeller.
  ///
  /// In en, this message translates to:
  /// **'By {seller}'**
  String productSeller(String seller);

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get fieldRequired;

  /// No description provided for @orderPlacedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Placed!'**
  String get orderPlacedTitle;

  /// No description provided for @orderPlacedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your order ({total}) has been placed with {payment}.'**
  String orderPlacedMessage(String total, String payment);

  /// No description provided for @productPrice.
  ///
  /// In en, this message translates to:
  /// **'EGP {price}'**
  String productPrice(String price);

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue exploring art supplies & local studios.'**
  String get loginSubtitle;

  /// No description provided for @loginAction.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginAction;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerTitle;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @newToCreateHub.
  ///
  /// In en, this message translates to:
  /// **'New to CreateHub? '**
  String get newToCreateHub;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orDivider;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @signUpWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Google'**
  String get signUpWithGoogle;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'sara.ahmed@example.com'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @passwordHintMin.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHintMin;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get confirmPasswordHint;

  /// No description provided for @joinAs.
  ///
  /// In en, this message translates to:
  /// **'I want to join as'**
  String get joinAs;

  /// No description provided for @roleBuyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get roleBuyer;

  /// No description provided for @roleArtistSeller.
  ///
  /// In en, this message translates to:
  /// **'Artist-Seller'**
  String get roleArtistSeller;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get fullNameRequired;

  /// No description provided for @studioDetails.
  ///
  /// In en, this message translates to:
  /// **'Studio Details'**
  String get studioDetails;

  /// No description provided for @shopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Name'**
  String get shopNameLabel;

  /// No description provided for @shopNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your shop name'**
  String get shopNameRequired;

  /// No description provided for @egyptianPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Egyptian Phone'**
  String get egyptianPhoneLabel;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Egyptian mobile number'**
  String get phoneInvalid;

  /// No description provided for @artistBioLabel.
  ///
  /// In en, this message translates to:
  /// **'Artist Bio'**
  String get artistBioLabel;

  /// No description provided for @artistBioHint.
  ///
  /// In en, this message translates to:
  /// **'Tell buyers about your work'**
  String get artistBioHint;

  /// No description provided for @profileTab.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTab;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// No description provided for @favoritesSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 saved item} other{{count} saved items}}'**
  String favoritesSaved(int count);

  /// No description provided for @sellerStudio.
  ///
  /// In en, this message translates to:
  /// **'My Artwork & Seller Studio'**
  String get sellerStudio;

  /// No description provided for @sellerStudioSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Artist-Seller Dashboard'**
  String get sellerStudioSubtitle;

  /// No description provided for @helpFaq.
  ///
  /// In en, this message translates to:
  /// **'Help & FAQ'**
  String get helpFaq;

  /// No description provided for @appPreferences.
  ///
  /// In en, this message translates to:
  /// **'App Preferences'**
  String get appPreferences;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @guestProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Join CreateHub'**
  String get guestProfileTitle;

  /// No description provided for @guestProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in or create an account to track orders, save favorites and manage your profile.'**
  String get guestProfileSubtitle;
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
