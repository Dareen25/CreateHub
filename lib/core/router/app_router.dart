import 'package:createhub/features/splash/presentation/view/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:createhub/features/cart/presentation/view/cart_screen.dart';
import 'package:createhub/features/home/presentation/view/home_screen.dart';
import 'package:createhub/features/profile/presentation/view/profile_screen.dart';
import 'package:createhub/core/shared_widgets/app_bottom_navigation_bar.dart';
import 'package:createhub/features/discovery/presentation/discovery_routes.dart';
import 'package:createhub/features/product_review/presentation/product_review_routes.dart';
import 'package:createhub/features/seller/presentation/seller_routes.dart';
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

      // Product Discovery (Member 2): sections, search. Full screen, above the bottom bar.
      ...discoveryRoutes,
      // Seller panel (Member 2): add / edit products and artworks.
      ...sellerRoutes(),
      // Admin: review, approve or reject submitted products
      ...productReviewRoutes(),

      ShellRoute(
        builder: (context, state, child) => Scaffold(
          body: child,
          bottomNavigationBar: AppBottomNavigationBar(
            currentIndex: NavHelper.getCurrentIndex(state.uri.path),
            onDestinationSelected: (index) =>
                NavHelper.onItemTapped(context, index),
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
    ],
  );
}
