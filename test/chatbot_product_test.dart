
import 'package:flutter_test/flutter_test.dart';
import 'package:createhub/features/chatbot/models/chatbot_product.dart';

void main() {
  group('Chatbot product tests', () {
    test('Parse product data from Firestore', () {
      final product = ChatbotProduct.fromFirestore('product1', {
        'name': {
          'en': 'Paint Set',
          'ar': 'طقم ألوان',
        },
        'price': 420,
        'stock': 10,
        'ratingAvg': 4.5,
        'categoryId': 'materials',
      });

      expect(product.id, 'product1');
      expect(product.nameEn, 'Paint Set');
      expect(product.nameAr, 'طقم ألوان');
      expect(product.price, 420.0);
      expect(product.stock, 10);
      expect(product.rating, 4.5);
      expect(product.inStock, isTrue);
    });

    test('Product with zero stock is unavailable', () {
      final product = ChatbotProduct.fromFirestore('product2', {
        'stock': 0,
        'price': 100,
      });

      expect(product.inStock, isFalse);
    });

    test('Parse artwork using unified chatbot model', () {
      final artwork = ChatbotProduct.fromArtwork('artwork1', {
        'titleEn': 'Felucca Sunset',
        'titleAr': 'فلوكة عند الغروب',
        'price': 1450,
        'type': 'paintings',
      });

      expect(artwork.id, 'artwork:artwork1');
      expect(artwork.nameEn, 'Felucca Sunset');
      expect(artwork.price, 1450.0);
      expect(artwork.categoryId, 'paintings');
      expect(artwork.stock, 1);
      expect(artwork.inStock, isTrue);
    });

    test('Handle product image stored as a list', () {
      final product = ChatbotProduct.fromFirestore('product3', {
        'imageUrl': ['https://example.com/image.png'],
      });

      expect(product.imageUrl, 'https://example.com/image.png');
    });

    test('Handle missing product image', () {
      final product = ChatbotProduct.fromFirestore('product4', {});

      expect(product.imageUrl, isEmpty);
    });

    test('Handle extra spaces in Firestore field names', () {
      final product = ChatbotProduct.fromFirestore('product5', {
        'price ': 200,
        'stock ': 5,
      });

      expect(product.price, 200.0);
      expect(product.stock, 5);
    });
  });
}
