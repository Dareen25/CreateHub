import 'package:createhub/features/onboarding/presentation/view/onboarding_screen.dart';
import 'package:createhub/features/splash/presentation/view/splash_screen.dart';
import 'package:go_router/go_router.dart';

import 'package:createhub/features/cart/presentation/view/cart_screen.dart';
import 'package:createhub/features/discovery/domain/discovery_logic.dart';
import 'package:createhub/features/discovery/presentation/pages/product_search_screen.dart';
import 'package:createhub/features/discovery/presentation/pages/section_screen.dart';
import 'package:createhub/features/home/presentation/view/home_screen.dart';
import 'package:createhub/features/profile/presentation/view/profile_screen.dart';
import 'package:createhub/features/auth/presentation/pages/login_screen.dart';
import 'package:createhub/features/auth/presentation/pages/register_screen.dart';
import 'package:createhub/features/auth/presentation/pages/forgot_password_screen.dart';
import 'package:flutter/widgets.dart';
import 'route_path.dart';

abstract class AppRouter {
  static final GoRouter goRouter = GoRouter(
    initialLocation: RoutePath.splashRoute,
    routes: [
      GoRoute(
        path: RoutePath.splashRoute,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RoutePath.onBoardingRoute,
        builder: (context, state) => const OnboardingScreen(),
      ),
      // Home with the three section pages nested under it, so the system back
      // button on a section returns to Home.
      GoRoute(
        path: RoutePath.homeRoute,
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: RoutePath.sectionRoute,
            builder: (context, state) {
              final section =
                  DiscoverySection.fromKey(state.pathParameters['key']) ??
                  DiscoverySection.artists;
              return SectionScreen(key: ValueKey(section), section: section);
            },
          ),
        ],
      ),
      GoRoute(
        path: RoutePath.searchRoute,
        builder: (context, state) => ProductSearchScreen(
          args: state.extra is ProductSearchArgs
              ? state.extra! as ProductSearchArgs
              : const ProductSearchArgs(),
        ),
      ),
      GoRoute(
        path: RoutePath.cartRoute,
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: RoutePath.profileRoute,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: RoutePath.loginRoute,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePath.registerRoute,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePath.forgotPasswordRoute,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
    ],
  );
}
