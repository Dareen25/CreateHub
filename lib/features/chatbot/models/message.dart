import 'package:createhub/mock/product.dart';

// use the shared ProductModel

class Message {
  final String content;
  final bool isUser;
  final List<Product> products;

  const Message({
    required this.content,
    required this.isUser,
    this.products = const [],
  });
}