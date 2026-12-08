import 'package:createhub/config/di/di.dart';
import 'package:createhub/core/router/app_router.dart';
import 'package:createhub/core/router/route_path.dart';
import 'package:createhub/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:createhub/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(configureDependencies);

  testWidgets('CreateHub opens login without Firebase configuration', (
    tester,
  ) async {
    AppRouter.goRouter.go(RoutePath.loginRoute);
    await tester.pumpWidget(const CreateHubApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
  });

  testWidgets(
    'unconfigured Firebase shows a setup message instead of crashing',
    (tester) async {
      AppRouter.goRouter.go(RoutePath.loginRoute);
      await tester.pumpWidget(const CreateHubApp());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'artist@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.tap(find.byType(FilledButton).first);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Authentication is not connected yet.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('home opens sections, gallery tab and cart', (tester) async {
    AppRouter.goRouter.go(RoutePath.homeRoute);
    await tester.pumpWidget(const CreateHubApp());
    await tester.pumpAndSettle();

    // Firebase is not configured in tests: Home must still render.
    expect(find.text('CreateHub'), findsOneWidget);
    expect(find.text('Artists & Art Supplies'), findsOneWidget);

    // Bottom bar -> Artists section page.
    await tester.tap(find.text('Artists').last);
    await tester.pumpAndSettle();
    expect(find.text('My Cart'), findsOneWidget);
    expect(find.text('Felucca Sunset Canvas'), findsOneWidget);
    final cartScrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('EGP 2,255'),
      200,
      scrollable: cartScrollable,
    );
    expect(find.text('EGP 2,255'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
    expect(find.text('Artists & Art Supplies'), findsOneWidget);
    expect(find.text('Art Supplies'), findsOneWidget);

    // Gallery tab switches the header (title + tab label).
    await tester.tap(find.text('Artists’ Gallery'));
    await tester.pumpAndSettle();
    expect(find.text('Artists’ Gallery'), findsNWidgets(2));

    // Other sections have no gallery tab.
    await tester.tap(find.text('DIY').last);
    await tester.pumpAndSettle();
    expect(find.text('DIY & Makers'), findsOneWidget);
    expect(find.text('Art Supplies'), findsNothing);

    // Back goes home; the cart icon opens the cart screen.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cart'));
    await tester.pumpAndSettle();
    expect(
      find.text('Items you add to your cart will appear here.'),
      findsOneWidget,
    );
  });

  testWidgets('cart updates quantity, promo code, and clear cart', (
    tester,
  ) async {
    getIt<CartCubit>().restoreSampleItems();
    AppRouter.goRouter.go(RoutePath.cartRoute);
    await tester.pumpWidget(const CreateHubApp());
    await tester.pumpAndSettle();

    // Initially 3 items and CREATE10 applied -> EGP 2,034.
    expect(find.text('3 items'), findsOneWidget);
    final cartScrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('EGP 2,255'),
      200,
      scrollable: cartScrollable,
    );
    expect(find.text('EGP 2,255'), findsOneWidget);

    // Scroll back up to Felucca Sunset Canvas and increment its quantity -> EGP 3,705.
    await tester.scrollUntilVisible(
      find.text('Felucca Sunset Canvas'),
      -200,
      scrollable: cartScrollable,
    );
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('4 items'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('EGP 3,705'),
      200,
      scrollable: cartScrollable,
    );
    expect(find.text('EGP 3,705'), findsOneWidget);

    // Apply promo code CREATE10 -> 10% discount (-366) -> EGP 3,339.
    await tester.scrollUntilVisible(
      find.byType(TextField),
      -200,
      scrollable: cartScrollable,
    );
    await tester.enterText(find.byType(TextField), 'CREATE10');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(
      find.text('Promo code CREATE10 applied (10% off).'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('EGP 3,339'),
      200,
      scrollable: cartScrollable,
    );
    expect(find.text('Promo (CREATE10)'), findsOneWidget);
    expect(find.text('EGP 3,339'), findsOneWidget);

    // Remove promo code by entering invalid code and tapping Apply.
    await tester.scrollUntilVisible(
      find.byType(TextField),
      -200,
      scrollable: cartScrollable,
    );
    await tester.enterText(find.byType(TextField), 'NONE');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid promo code.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('EGP 3,705'),
      200,
      scrollable: cartScrollable,
    );
    expect(find.text('Promo (CREATE10)'), findsNothing);
    expect(find.text('EGP 3,705'), findsOneWidget);
  });

  testWidgets('cart renders cleanly in dark mode', (tester) async {
    getIt<CartCubit>().restoreSampleItems();
    AppRouter.goRouter.go(RoutePath.cartRoute);
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(platformBrightness: Brightness.dark),
        child: CreateHubApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Cart'), findsOneWidget);
    expect(find.text('Felucca Sunset Canvas'), findsOneWidget);
  });

  testWidgets('checkout opens from cart and updates delivery total', (
    tester,
  ) async {
    getIt<CartCubit>().restoreSampleItems();
    AppRouter.goRouter.go(RoutePath.cartRoute);
    await tester.pumpWidget(const CreateHubApp());
    await tester.pumpAndSettle();

    final cartScrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Checkout'),
      200,
      scrollable: cartScrollable,
    );
    await tester.drag(cartScrollable, const Offset(0, -150));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();

    expect(find.text('Delivery Address'), findsOneWidget);
    expect(find.text('Place Order • EGP 2,255'), findsOneWidget);

    final checkoutScrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Express'),
      200,
      scrollable: checkoutScrollable,
    );
    await tester.tap(find.text('Express'));
    await tester.pumpAndSettle();
    expect(find.text('Place Order • EGP 2,295'), findsOneWidget);
  });
}
