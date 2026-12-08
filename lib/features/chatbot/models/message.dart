import 'package:createhub/features/chatbot/models/chatbot_product.dart';

class Message {
  final String content;
  final bool isUser;
  final List<ChatbotProduct> products;

  const Message({
    required this.content,
    required this.isUser,
    this.products = const [],
  });
}