import 'package:equatable/equatable.dart';

class CartItem extends Equatable {
  const CartItem({
    required this.id,
    required this.title,
    required this.seller,
    required this.price,
    this.quantity = 1,
    this.customizationNote,
    this.imageUrl,
    this.itemType = 'product',
    this.stock = 0,
  });

  final String id;
  final String title;
  final String seller;
  final double price;
  final int quantity;
  final String? customizationNote;
  final String? imageUrl;

  /// `product` or `artwork`. Stored with the order so tracking can tell them apart.
  final String itemType;

  /// Available units. `0` means the catalog did not report a limit.
  final int stock;

  bool get isAtStockLimit => stock > 0 && quantity >= stock;

  CartItem copyWith({
    String? id,
    String? title,
    String? seller,
    double? price,
    int? quantity,
    String? customizationNote,
    String? imageUrl,
    String? itemType,
    int? stock,
  }) {
    return CartItem(
      id: id ?? this.id,
      title: title ?? this.title,
      seller: seller ?? this.seller,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      customizationNote: customizationNote ?? this.customizationNote,
      imageUrl: imageUrl ?? this.imageUrl,
      itemType: itemType ?? this.itemType,
      stock: stock ?? this.stock,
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
        imageUrl,
        itemType,
        stock,
      ];
}
