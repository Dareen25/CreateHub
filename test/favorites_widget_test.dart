
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:createhub/features/discovery/data/discovery_models.dart';
import 'package:createhub/features/favorites/presentation/widgets/favorite_item_card.dart';
import 'package:createhub/l10n/generated/app_localizations.dart';

// Create test product data.
Product createProduct({int stock = 5}) {
  return Product.fromMap('product1', {
    'name': {
      'en': 'Paint Set',
      'ar': 'طقم ألوان',
    },
    'sellerName': 'Nile Studio',
    'price': 200,
    'stock': stock,
  });
}

// Render the actual widget without Firebase.
Widget buildCard({
  required Product product,
  required VoidCallback onRemove,
  VoidCallback? onMoveToCart,
  Locale locale = const Locale('en'),
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates:
        AppLocalizations.localizationsDelegates,
    supportedLocales:
        AppLocalizations.supportedLocales,
    home: Scaffold(
      body: FavoriteItemCard(
        product: product,
        onRemove: onRemove,
        onMoveToCart: onMoveToCart,
      ),
    ),
  );
}

void main() {
  group('Favorites widget tests', () {
    testWidgets('Display saved product information',
        (tester) async {
      await tester.pumpWidget(buildCard(
        product: createProduct(),
        onRemove: () {},
      ));
      await tester.pumpAndSettle();

      expect(find.text('Paint Set'), findsOneWidget);
      expect(find.textContaining('Nile Studio'), findsOneWidget);
      expect(find.textContaining('200'), findsOneWidget);
    });

    testWidgets('Remove favorite button triggers action',
        (tester) async {
      bool removed = false;

      await tester.pumpWidget(buildCard(
        product: createProduct(),
        onRemove: () => removed = true,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.favorite));

      expect(removed, isTrue);
    });

    testWidgets('Move available product to cart',
        (tester) async {
      bool moved = false;

      await tester.pumpWidget(buildCard(
        product: createProduct(),
        onRemove: () {},
        onMoveToCart: () => moved = true,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FilledButton));

      expect(moved, isTrue);
    });

    testWidgets('Disable cart button for out-of-stock product',
        (tester) async {
      await tester.pumpWidget(buildCard(
        product: createProduct(stock: 0),
        onRemove: () {},
        onMoveToCart: () {},
      ));
      await tester.pumpAndSettle();

      final button = tester.widget<FilledButton>(
        find.byType(FilledButton),
      );

      expect(button.onPressed, isNull);
    });

    testWidgets('Display product name in Arabic',
        (tester) async {
      await tester.pumpWidget(buildCard(
        product: createProduct(),
        onRemove: () {},
        locale: const Locale('ar'),
      ));
      await tester.pumpAndSettle();

      expect(find.text('طقم ألوان'), findsOneWidget);
    });
  });
}
