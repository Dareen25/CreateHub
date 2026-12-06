import 'package:equatable/equatable.dart';

import '../../domain/entities/cart_item.dart';

enum PromoStatus { none, applied, invalid, cleared }

class CartState extends Equatable {
  const CartState({
    this.items = const [],
    this.appliedPromoCode,
    this.discountPercent = 0,
    this.promoStatus = PromoStatus.none,
  });

  final List<CartItem> items;
  final String? appliedPromoCode;
  final int discountPercent;
  final PromoStatus promoStatus;

  int get totalItemsCount {
    int count = 0;
    for (final item in items) {
      count += item.quantity;
    }
    return count;
  }

  double get subtotal {
    double sum = 0;
    for (final item in items) {
      sum += item.price * item.quantity;
    }
    return sum;
  }

  double get discount {
    if (appliedPromoCode == null || discountPercent <= 0) return 0;
    return subtotal * (discountPercent / 100);
  }

  double get delivery => items.isEmpty ? 0 : 45;

  double get total => subtotal - discount + delivery;

  CartState copyWith({
    List<CartItem>? items,
    String? appliedPromoCode,
    int? discountPercent,
    bool clearPromoCode = false,
    PromoStatus? promoStatus,
  }) {
    return CartState(
      items: items ?? this.items,
      appliedPromoCode: clearPromoCode
          ? null
          : (appliedPromoCode ?? this.appliedPromoCode),
      discountPercent: clearPromoCode
          ? 0
          : (discountPercent ?? this.discountPercent),
      promoStatus: promoStatus ?? PromoStatus.none,
    );
  }

  @override
  List<Object?> get props => [
        items,
        appliedPromoCode,
        discountPercent,
        promoStatus,
      ];
}
