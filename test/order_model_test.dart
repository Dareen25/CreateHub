
import 'package:flutter_test/flutter_test.dart';
import 'package:createhub/features/orders/data/models/order_model.dart';

void main() {
  group('Order model tests', () {
    test('Parse order item data', () {
      final item = OrderItemModel.fromMap({
        'itemId': 'product1',
        'itemType': 'product',
        'name': 'Paint Set',
        'price': 200,
        'quantity': 2,
        'artistName': 'Nile Studio',
      });

      expect(item.itemId, 'product1');
      expect(item.itemType, 'product');
      expect(item.name, 'Paint Set');
      expect(item.price, 200.0);
      expect(item.quantity, 2);
      expect(item.artistName, 'Nile Studio');
    });

    test('Handle missing order item fields', () {
      final item = OrderItemModel.fromMap({});

      expect(item.name, 'Untitled Piece');
      expect(item.price, 0.0);
      expect(item.quantity, 1);
      expect(item.imageUrl, isEmpty);
    });

    test('Convert order item to map', () {
      final item = OrderItemModel.fromMap({
        'itemId': 'product1',
        'name': 'Paint Set',
        'price': 200,
        'quantity': 2,
        'variant': 'Large',
      });

      final map = item.toMap();

      expect(map['itemId'], 'product1');
      expect(map['price'], 200.0);
      expect(map['quantity'], 2);
      expect(map['variant'], 'Large');
    });

    test('Order item survives serialization round trip', () {
      final original = OrderItemModel.fromMap({
        'itemId': 'artwork1',
        'itemType': 'artwork',
        'name': 'Felucca Sunset',
        'price': 1450,
        'quantity': 1,
        'artistName': 'Sara Ahmed',
      });

      final restored = OrderItemModel.fromMap(
        original.toMap(),
      );

      expect(restored.toMap(), original.toMap());
    });
  });
}
