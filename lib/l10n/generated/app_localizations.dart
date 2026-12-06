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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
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

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue exploring CreateHub.'**
  String get loginSubtitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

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

  /// No description provided for @loginAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginAction;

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

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters for your password.'**
  String get passwordTooShort;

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

  /// No description provided for @bySeller.
  ///
  /// In en, this message translates to:
  /// **'by {seller}'**
  String bySeller(String seller);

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

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @currencyEgp.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currencyEgp;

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

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get fieldRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 11-digit Egyptian phone number.'**
  String get phoneInvalid;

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
