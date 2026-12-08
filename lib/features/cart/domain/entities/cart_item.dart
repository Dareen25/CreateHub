import 'package:equatable/equatable.dart';

class CartItem extends Equatable {
  const CartItem({
    required this.id,
    required this.title,
    required this.seller,
    required this.price,
    this.quantity = 1,
    this.customizationNote,
  });

  final String id;
  final String title;
  final String seller;
  final double price;
  final int quantity;
  final String? customizationNote;

  CartItem copyWith({
    String? id,
    String? title,
    String? seller,
    double? price,
    int? quantity,
    String? customizationNote,
  }) {
    return CartItem(
      id: id ?? this.id,
      title: title ?? this.title,
      seller: seller ?? this.seller,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      customizationNote: customizationNote ?? this.customizationNote,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        seller,
        price,
        quantity,
        customizationNote,
      ];
}
