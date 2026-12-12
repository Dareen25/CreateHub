abstract class RoutePath {
  static const String splashRoute = '/splash';
  static const String homeRoute = '/';
  static const String sectionRoute = 'section/:key';
  static const String searchRoute = '/search';
  static const String cartRoute = '/cart';
  static const String checkoutRoute = '/checkout';
  static const String onBoardingRoute = '/onboarding';
  static const String profileRoute = '/profile';
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String forgotPasswordRoute = '/forgot-password';

  /// Full path of a section page, e.g. `/section/artists`.
  static String section(String key) => '/section/$key';

  static const String orderConfirmedRoute = '/order-confirmed';
  static const String orderTrackingRoute = '/order-tracking';
  static const String chatbotRoute = '/chatbot';
  static const String favoritesRoute = '/favorites';

  // Profile sub-pages
  static const String editProfileRoute = '/profile/edit';
  static const String ordersRoute = '/orders';
  static const String sellerStudioRoute = '/seller-studio';
  static const String helpRoute = '/help';
}