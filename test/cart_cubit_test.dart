
import 'package:flutter_test/flutter_test.dart';
import 'package:createhub/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:createhub/features/cart/domain/entities/cart_item.dart';

void main() {
  late CartCubit cubit;

  const item = CartItem(
    id: 'product1',
    title: 'Paint Set',
    seller: 'Nile Studio',
    price: 200,
    stock: 3,
  );

  setUp(() {
    cubit = CartCubit();
  });

  tearDown(() async {
    await cubit.close();
  });

  group('Cart tests', () {
    test('Cart is initially empty', () {
      expect(cubit.state.items, isEmpty);
    });

    test('Add product to cart', () {
      final added = cubit.addItem(item);

      expect(added, isTrue);
      expect(cubit.state.items.length, 1);
      expect(cubit.state.items.first.id, 'product1');
    });

    test('Adding the same product increases quantity', () {
      cubit.addItem(item);
      cubit.addItem(item);

      expect(cubit.state.items.length, 1);
      expect(cubit.state.items.first.quantity, 2);
    });

    test('Quantity cannot exceed available stock', () {
      cubit.addItem(item);
      cubit.addItem(item);
      cubit.addItem(item);

      final added = cubit.addItem(item);

      expect(added, isFalse);
      expect(cubit.state.items.first.quantity, 3);
    });

    test('Increment product quantity', () {
      cubit.addItem(item);
      cubit.incrementQuantity(item.id);

      expect(cubit.state.items.first.quantity, 2);
    });

    test('Decrement product quantity', () {
      cubit.addItem(item);
      cubit.incrementQuantity(item.id);
      cubit.decrementQuantity(item.id);

      expect(cubit.state.items.first.quantity, 1);
    });

    test('Remove product from cart', () {
      cubit.addItem(item);
      cubit.removeItem(item.id);

      expect(cubit.state.items, isEmpty);
    });

    test('Apply valid promo code', () {
      cubit.addItem(item);
      cubit.applyPromoCode('CREATE10');

      expect(cubit.state.appliedPromoCode, 'CREATE10');
      expect(cubit.state.discountPercent, 10);
    });

    test('Clear all cart items', () {
      cubit.addItem(item);
      cubit.clearCart();

      expect(cubit.state.items, isEmpty);
    });
  });
}
