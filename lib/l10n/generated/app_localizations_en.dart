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
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to continue exploring CreateHub.';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle => 'Join the CreateHub creative community.';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email and we’ll send you a reset link.';

  @override
  String get emailLabel => 'Email address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get loginAction => 'Sign in';

  @override
  String get registerAction => 'Create account';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get sendResetEmail => 'Send reset email';

  @override
  String get backToLogin => 'Back to sign in';

  @override
  String get noAccountRegister => 'New to CreateHub? Create an account';

  @override
  String get haveAccountLogin => 'Already have an account? Sign in';

  @override
  String get emailRequired => 'Please enter your email address.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordRequired => 'Please enter your password.';

  @override
  String get passwordTooShort => 'Use at least 6 characters for your password.';

  @override
  String get passwordsDoNotMatch => 'The passwords do not match.';

  @override
  String get authInvalidCredentials => 'The email or password is incorrect.';

  @override
  String get authUserDisabled =>
      'This account has been disabled. Contact support.';

  @override
  String get authUserNotFound => 'No account was found for that email.';

  @override
  String get authEmailInUse => 'An account already exists for that email.';

  @override
  String get authTooManyRequests =>
      'Too many attempts. Please wait and try again.';

  @override
  String get authNetworkError =>
      'Connection problem. Check your internet and try again.';

  @override
  String get authGenericError =>
      'We couldn’t complete that request. Please try again.';

  @override
  String get firebaseNotConfigured =>
      'Authentication is not connected yet. Complete the Firebase setup steps in FIREBASE_SETUP.md.';

  @override
  String get resetEmailSent =>
      'If an account uses this email, a password reset link has been sent.';

  @override
  String get splashMarketplace => 'Egypt Marketplace';

  @override
  String get splashTagline => 'Create • Build • Inspire';

  @override
  String get splashFooter => 'Connecting Egyptian makers & artists';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get Started';

  @override
  String get onboarding1Title =>
      'Discover Art Supplies, DIY Kits & Handmade Gifts';

  @override
  String get onboarding1Description =>
      'Browse curated pigments, electronics maker kits, and one-of-a-kind crafts from creators across Egypt.';

  @override
  String get onboarding2Title =>
      'Support Local Artists & Customize Your Own Creations';

  @override
  String get onboarding2Description =>
      'Order original artworks directly from Egyptian studios or personalize gifts with custom colors, engraving, and notes.';

  @override
  String get myCart => 'My Cart';

  @override
  String cartItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get clearCart => 'Clear cart';

  @override
  String get clearCartConfirmTitle => 'Clear cart?';

  @override
  String get clearCartConfirmMessage => 'Remove all items from your cart?';

  @override
  String get cancel => 'Cancel';

  @override
  String get clear => 'Clear';

  @override
  String bySeller(String seller) {
    return 'by $seller';
  }

  @override
  String get promoCodeHint => 'Enter promo code';

  @override
  String get apply => 'Apply';

  @override
  String get subtotal => 'Subtotal';

  @override
  String promoWithCode(String code) {
    return 'Promo ($code)';
  }

  @override
  String get deliveryCairo => 'Delivery (Cairo)';

  @override
  String get total => 'Total';

  @override
  String get checkout => 'Checkout';

  @override
  String get emptyCartTitle => 'Your cart is empty';

  @override
  String get restoreSampleItems => 'Load sample items';

  @override
  String promoAppliedMessage(String code, int percent) {
    return 'Promo code $code applied ($percent% off).';
  }

  @override
  String get promoInvalidMessage => 'Invalid promo code.';

  @override
  String get promoClearedMessage => 'Promo code removed.';

  @override
  String get checkoutSuccessTitle => 'Order Ready!';

  @override
  String checkoutSuccessMessage(String total) {
    return 'Your total is $total. Full checkout will be connected soon.';
  }

  @override
  String get ok => 'OK';

  @override
  String get currencyEgp => 'EGP';

  @override
  String get deliveryAddress => 'Delivery Address';

  @override
  String get governorate => 'Governorate';

  @override
  String get cityDistrict => 'City / District';

  @override
  String get cityDistrictHint => 'Maadi';

  @override
  String get streetBuilding => 'Street & Building';

  @override
  String get streetBuildingHint => '14 Road 9, Apt 6';

  @override
  String get egyptianPhone => 'Egyptian Phone';

  @override
  String get egyptianPhoneHint => '010 1234 5678';

  @override
  String get govCairo => 'Cairo';

  @override
  String get govGiza => 'Giza';

  @override
  String get govAlexandria => 'Alexandria';

  @override
  String get deliveryMethod => 'Delivery Method';

  @override
  String get standardDelivery => 'Standard';

  @override
  String get standardDeliverySubtitle => '2–3 business days';

  @override
  String get expressDelivery => 'Express';

  @override
  String get expressDeliverySubtitle => 'Next-day courier';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get cashOnDelivery => 'Cash on Delivery';

  @override
  String get cashOnDeliverySubtitle => 'Pay at your doorstep';

  @override
  String get creditDebitCard => 'Credit / Debit Card';

  @override
  String get creditDebitCardSubtitle => 'Visa, Mastercard, Meeza';

  @override
  String get mobileWallet => 'Mobile Wallet';

  @override
  String get mobileWalletSubtitle => 'Vodafone Cash / InstaPay';

  @override
  String orderTotalWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Order Total ($_temp0)';
  }

  @override
  String get promoAppliedBadge => 'Promo applied';

  @override
  String placeOrderWithTotal(String total) {
    return 'Place Order • $total';
  }

  @override
  String get fieldRequired => 'This field is required.';

  @override
  String get phoneInvalid => 'Enter a valid 11-digit Egyptian phone number.';

  @override
  String get orderPlacedTitle => 'Order Placed!';

  @override
  String orderPlacedMessage(String total, String payment) {
    return 'Your order ($total) has been placed with $payment.';
  }
}
