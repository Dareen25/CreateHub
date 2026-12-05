import 'package:createhub/config/di/di.dart';
import 'package:createhub/core/router/app_router.dart';
import 'package:createhub/core/router/route_path.dart';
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
}
