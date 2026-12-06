import 'package:createhub/features/onboarding/presentation/view/onboarding_screen.dart';
import 'package:createhub/features/splash/presentation/view/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:createhub/features/cart/presentation/view/cart_screen.dart';
import 'package:createhub/features/checkout/presentation/view/checkout_screen.dart';
import 'package:createhub/features/home/presentation/view/home_screen.dart';
import 'package:createhub/features/profile/presentation/view/profile_screen.dart';
import 'package:createhub/features/auth/presentation/pages/login_screen.dart';
import 'package:createhub/features/auth/presentation/pages/register_screen.dart';
import 'package:createhub/features/auth/presentation/pages/forgot_password_screen.dart';
import 'package:createhub/core/shared_widgets/custom_buttom_navigation_bar.dart';

import 'nav_helper.dart';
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

      ShellRoute(
        builder: (context, state, child) => Scaffold(
          body: child,
          bottomNavigationBar: CustomBottomNavigationBar(
            currentIndex: NavHelper.getCurrentIndex(state.uri.path),
            onTap: (index) => NavHelper.onItemTapped(context, index),
          ),
        ),
        routes: [
          GoRoute(
            path: RoutePath.homeRoute,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: RoutePath.cartRoute,
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: RoutePath.profileRoute,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: RoutePath.checkoutRoute,
        builder: (context, state) => const CheckoutScreen(),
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
