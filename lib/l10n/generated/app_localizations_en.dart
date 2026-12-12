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
  String get gallery => 'Gallery';

  @override
  String get artistsGallery => 'Artists’ Gallery';

  @override
  String get galleryHint => 'Search artworks or artists…';

  @override
  String get allLabel => 'All';

  @override
  String get productsTitle => 'Products';

  @override
  String get noResults => 'Nothing found';

  @override
  String get noResultsHint => 'Try another keyword or clear the filters.';

  @override
  String get retry => 'Try again';

  @override
  String get discoveryLoadError =>
      'We couldn’t load the catalog. Check your connection and try again.';

  @override
  String get discoveryPermissionDenied =>
      'The catalog can’t be read yet. Check the Firestore security rules.';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortFeatured => 'Featured';

  @override
  String get sortPriceLow => 'Price: low to high';

  @override
  String get sortPriceHigh => 'Price: high to low';

  @override
  String get sortRating => 'Top rated';

  @override
  String get sortNameAz => 'Name A–Z';

  @override
  String get priceRange => 'Price range';

  @override
  String get minPrice => 'Min';

  @override
  String get maxPrice => 'Max';

  @override
  String get inStockOnly => 'In stock only';

  @override
  String get minRating => 'Minimum rating';

  @override
  String get anyRating => 'Any';

  @override
  String get applyFilters => 'Apply';

  @override
  String get resetFilters => 'Reset';

  @override
  String get currencyEgp => 'EGP';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String bySeller(String name) {
    return 'By $name';
  }

  @override
  String byArtist(String name) {
    return 'By $name';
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
  String get addedToCart => 'Added to your cart';

  @override
  String get orderFailed => 'Couldn\'t place the order. Please try again.';

  @override
  String get signInToCheckout => 'Sign in to place your order.';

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
  String itemsCount(int count) {
    return '$count items';
  }

  @override
  String artworkSize(String size) {
    return 'Size: $size';
  }

  @override
  String get close => 'Close';

  @override
  String get subcategories => 'Subcategories';

  @override
  String get heroSubtitle => 'Curated supplies & local art across Egypt.';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get featuredCreations => 'Featured Creations';

  @override
  String get artistsCardTitle => 'Artists & Art Supplies';

  @override
  String get artistsCardSubtitle => 'Paints, Canvases & Local Gallery';

  @override
  String get diyCardTitle => 'DIY & Makers';

  @override
  String get diyCardSubtitle => 'Tools & Kits';

  @override
  String get handmadeCardTitle => 'Handmade & Gifts';

  @override
  String get handmadeCardSubtitle => 'Custom Pieces';

  @override
  String get navArtists => 'Artists';

  @override
  String get navDiy => 'DIY';

  @override
  String get navHandmade => 'Handmade';

  @override
  String get artistsPageSubtitle =>
      'Studio-grade pigments, brushes, and original Egyptian artworks.';

  @override
  String get artistsSearchHint => 'Search art supplies, brushes, paints…';

  @override
  String get artistsBrowse => 'Browse Supplies';

  @override
  String get artistsGrid => 'Popular Supplies';

  @override
  String get diyPageSubtitle => 'Tools, materials and kits for your ideas.';

  @override
  String get diySearchHint => 'Search tools, DIY kits, wood…';

  @override
  String get diyBrowse => 'Shop by Category';

  @override
  String get diyGrid => 'Featured Kits & Tools';

  @override
  String get handmadePageSubtitle =>
      'Unique pieces for you and your loved ones.';

  @override
  String get handmadeSearchHint => 'Search handmade gifts, ceramics…';

  @override
  String get handmadeBrowse => 'Explore Gifts';

  @override
  String get handmadeGrid => 'Curated Handmade';

  @override
  String get tabArtSupplies => 'Art Supplies';

  @override
  String get gallerySubtitle => 'Discover and support amazing artists.';

  @override
  String get moreLabel => 'More';

  @override
  String get addToCartTooltip => 'Add to cart';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get aiAssistant => 'AI assistant';

  @override
  String get chatbotTitle => 'CreateHub AI';

  @override
  String get chatbotSubtitle => 'Creative Shopping Assistant';

  @override
  String get chatbotWelcome =>
      'Ahlan! Looking for art supplies, DIY tools, or handmade gifts? Let me help you find the right products!';

  @override
  String get chatbotHint => 'Ask about products or gifts...';

  @override
  String get chatbotGiftSuggestion => 'Gifts under EGP 500';

  @override
  String get chatbotArtSuggestion => 'Art supplies for beginners';

  @override
  String get chatbotDiySuggestion => 'DIY project supplies';

  @override
  String get chatbotHandmadeSuggestion => 'Handmade gifts';

  @override
  String get chatbotBudgetSuggestion => 'Budget-friendly products';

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

  @override
  String get ok => 'OK';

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
  String get favorites => 'Favorites';

  @override
  String get allCategories => 'All';

  @override
  String get artSupplies => 'Art Supplies';

  @override
  String get artworks => 'Artworks';

  @override
  String get emptyFavorites => 'You haven\'t saved any products yet.';

  @override
  String get emptyFavoritesCategory => 'No saved products in this category.';

  @override
  String get moveToCart => 'Move to cart';

  @override
  String get favoritesError => 'Something went wrong. Please try again.';

  @override
  String savedProducts(int count) {
    return '$count saved';
  }

  @override
  String get promoAppliedBadge => 'Promo applied';

  @override
  String placeOrderWithTotal(String total) {
    return 'Place Order • $total';
  }

  @override
  String productSeller(String seller) {
    return 'By $seller';
  }

  @override
  String get fieldRequired => 'This field is required.';

  @override
  String get orderPlacedTitle => 'Order Placed!';

  @override
  String orderPlacedMessage(String total, String payment) {
    return 'Your order ($total) has been placed with $payment.';
  }

  @override
  String productPrice(String price) {
    return 'EGP $price';
  }

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle =>
      'Sign in to continue exploring art supplies & local studios.';

  @override
  String get loginAction => 'Sign In';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters';

  @override
  String get createAccount => 'Create Account';

  @override
  String get newToCreateHub => 'New to CreateHub? ';

  @override
  String get orDivider => 'OR';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get signUpWithGoogle => 'Sign up with Google';

  @override
  String get emailHint => 'sara.ahmed@example.com';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get passwordHintMin => 'At least 8 characters';

  @override
  String get confirmPasswordHint => 'Re-enter your password';

  @override
  String get joinAs => 'I want to join as';

  @override
  String get roleBuyer => 'Buyer';

  @override
  String get roleArtistSeller => 'Artist-Seller';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get fullNameRequired => 'Please enter your name';

  @override
  String get studioDetails => 'Studio Details';

  @override
  String get shopNameLabel => 'Shop Name';

  @override
  String get shopNameRequired => 'Please enter your shop name';

  @override
  String get egyptianPhoneLabel => 'Egyptian Phone';

  @override
  String get phoneInvalid => 'Enter a valid Egyptian mobile number';

  @override
  String get artistBioLabel => 'Artist Bio';

  @override
  String get artistBioHint => 'Tell buyers about your work';

  @override
  String get profileTab => 'Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get myOrders => 'My Orders';

  @override
  String favoritesSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved items',
      one: '1 saved item',
    );
    return '$_temp0';
  }

  @override
  String get sellerStudio => 'My Artwork & Seller Studio';

  @override
  String get sellerStudioSubtitle => 'Artist-Seller Dashboard';

  @override
  String get helpFaq => 'Help & FAQ';

  @override
  String get appPreferences => 'App Preferences';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get languageLabel => 'Language';

  @override
  String get logOut => 'Log Out';

  @override
  String get guestProfileTitle => 'Join CreateHub';

  @override
  String get guestProfileSubtitle =>
      'Log in or create an account to track orders, save favorites and manage your profile.';
}
