import 'package:createhub/features/onboarding/presentation/view/onboarding_screen.dart';
import 'package:createhub/features/profile/presentation/screens/profile_tab.dart';
import 'package:createhub/features/splash/presentation/view/splash_screen.dart';
import 'package:go_router/go_router.dart';

import 'package:createhub/features/cart/presentation/view/cart_screen.dart';
import 'package:createhub/features/checkout/presentation/view/checkout_screen.dart';
import 'package:createhub/features/discovery/domain/discovery_logic.dart';
import 'package:createhub/features/discovery/presentation/pages/product_search_screen.dart';
import 'package:createhub/features/discovery/presentation/pages/section_screen.dart';
import 'package:createhub/features/home/presentation/view/home_screen.dart';
import 'package:createhub/features/auth/presentation/pages/login_screen.dart';
import 'package:createhub/features/auth/presentation/pages/register_screen.dart';
import 'package:createhub/features/auth/presentation/pages/forgot_password_screen.dart';
import 'package:flutter/widgets.dart';

import 'package:createhub/features/orders/presentation/view/order_confirmed_screen.dart';
import 'package:createhub/features/orders/presentation/view/order_tracking_screen.dart';
import 'package:createhub/core/widgets/coming_soon_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:createhub/features/chatbot/data/repositories/chatbot_repository.dart';
import 'package:createhub/features/chatbot/presentation/cubit/chatbot_cubit.dart';
import 'package:createhub/features/chatbot/presentation/view/chatbot_screen.dart';
import 'package:createhub/features/favorites/presentation/view/favorites_screen.dart';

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
        builder: (context, state) => const ProfileTab(),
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

      // Order confirmed route.
      GoRoute(
        path: RoutePath.orderConfirmedRoute,
        builder: (context, state) {
          final orderId = state.extra as String? ?? '';
          return OrderConfirmedScreen(orderId: orderId);
        },
      ),

      // Order tracking route.
      GoRoute(
        path: RoutePath.orderTrackingRoute,
        builder: (context, state) {
          final orderId = state.extra as String? ?? '';
          return OrderTrackingScreen(orderId: orderId);
        },
      ),

      // Chatbot route.
      GoRoute(
        path: RoutePath.chatbotRoute,
        builder: (context, state) {
          return BlocProvider(
            create: (context) {
              final chatbotRepository = ChatbotRepository();

              return ChatbotCubit(chatbotRepository);
            },
            child: const ChatbotScreen(),
          );
        },
      ),
      GoRoute(
        path: RoutePath.editProfileRoute,
        builder: (context, state) =>
            const ComingSoonScreen(title: 'Edit Profile'),
      ),
      GoRoute(
        path: RoutePath.ordersRoute,
        builder: (context, state) => const ComingSoonScreen(title: 'My Orders'),
      ),
      GoRoute(
        path: RoutePath.sellerStudioRoute,
        builder: (context, state) =>
            const ComingSoonScreen(title: 'Seller Studio'),
      ),
      GoRoute(
        path: RoutePath.helpRoute,
        builder: (context, state) =>
            const ComingSoonScreen(title: 'Help & FAQ'),
      ),
      // Favorites route.
      GoRoute(
        path: RoutePath.favoritesRoute,
        builder: (context, state) => const FavoritesScreen(),
      ),
    ],
  );
}
