
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:createhub/features/checkout/presentation/widgets/checkout_option_cards.dart';

void main() {
  testWidgets('Display delivery option and price', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DeliveryOptionCard(
            title: 'Standard',
            subtitle: '3-4 days',
            priceLabel: 'EGP 45',
            isSelected: true,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Standard'), findsOneWidget);
    expect(find.text('3-4 days'), findsOneWidget);
    expect(find.text('EGP 45'), findsOneWidget);
  });

  testWidgets('Select express delivery', (tester) async {
    bool selected = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DeliveryOptionCard(
            title: 'Express',
            subtitle: '1-2 days',
            priceLabel: 'EGP 85',
            isSelected: false,
            onTap: () => selected = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Express'));

    expect(selected, isTrue);
  });

  testWidgets('Display payment method', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PaymentOptionCard(
            icon: Icons.money,
            title: 'Cash on Delivery',
            subtitle: 'Pay when delivered',
            isSelected: true,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Cash on Delivery'), findsOneWidget);
    expect(find.text('Pay when delivered'), findsOneWidget);
    expect(find.byIcon(Icons.money), findsOneWidget);
  });

  testWidgets('Select card payment option', (tester) async {
    bool selected = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PaymentOptionCard(
            icon: Icons.credit_card,
            title: 'Card',
            subtitle: 'Pay by card',
            isSelected: false,
            onTap: () => selected = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Card'));

    expect(selected, isTrue);
  });
}
