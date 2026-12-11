import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/cart_item.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  // Map of promo code -> discount percentage so any code/percent is handled dynamically.
  static const Map<String, int> promoDiscounts = {
    'CREATE10': 10,
  };

  static const List<CartItem> _sampleItems = [
    CartItem(
      id: '1',
      title: 'Felucca Sunset Canvas',
      seller: 'Sara Ahmed',
      price: 1450,
      customizationNote: 'Peach Frame · "Made for Nourhan"',
    ),
    CartItem(
      id: '2',
      title: 'Gouache Paint Set (24)',
      seller: 'Nile Studio',
      price: 420,
    ),
    CartItem(
      id: '3',
      title: 'Boho Macrame Wall Piece',
      seller: 'Mariam Crafts',
      price: 340,
    ),
  ];

  /// Returns false when [newItem] is already at its stock limit.
  bool addItem(CartItem newItem) {
    final updatedItems = List<CartItem>.from(state.items);
    final existingIndex = updatedItems.indexWhere(
      (item) => item.id == newItem.id,
    );

    if (existingIndex != -1) {
      final existing = updatedItems[existingIndex];
      final stock = newItem.stock > 0 ? newItem.stock : existing.stock;
      var quantity = existing.quantity + newItem.quantity;
      if (stock > 0 && quantity > stock) quantity = stock;
      if (quantity == existing.quantity) return false;

      updatedItems[existingIndex] = existing.copyWith(
        title: newItem.title,
        seller: newItem.seller,
        price: newItem.price,
        quantity: quantity,
        imageUrl: newItem.imageUrl ?? existing.imageUrl,
        itemType: newItem.itemType,
        stock: stock,
        customizationNote:
            newItem.customizationNote ?? existing.customizationNote,
      );
    } else {
      updatedItems.add(newItem);
    }

    emit(state.copyWith(items: updatedItems));
    return true;
  }

  void incrementQuantity(String itemId) {
    final updatedItems = state.items.map((item) {
      if (item.id == itemId && !item.isAtStockLimit) {
        return item.copyWith(quantity: item.quantity + 1);
      }
      return item;
    }).toList();

    emit(state.copyWith(items: updatedItems));
  }

  void decrementQuantity(String itemId) {
    final updatedItems = state.items.map((item) {
      if (item.id == itemId && item.quantity > 1) {
        return item.copyWith(quantity: item.quantity - 1);
      }
      return item;
    }).toList();

    emit(state.copyWith(items: updatedItems));
  }

  void removeItem(String itemId) {
    final updatedItems = state.items
        .where((item) => item.id != itemId)
        .toList();

    emit(
      state.copyWith(
        items: updatedItems,
        clearPromoCode: updatedItems.isEmpty,
      ),
    );
  }

  void clearCart() {
    emit(
      state.copyWith(
        items: const [],
        clearPromoCode: true,
        promoStatus: PromoStatus.none,
      ),
    );
  }

  void restoreSampleItems() {
    emit(
      const CartState(
        items: _sampleItems,
      ),
    );
  }

  void applyPromoCode(String rawCode) {
    final code = rawCode.trim().toUpperCase();

    if (code.isEmpty) {
      emit(
        state.copyWith(
          clearPromoCode: true,
          promoStatus: PromoStatus.cleared,
        ),
      );
      return;
    }

    final discountPercent = promoDiscounts[code];
    if (discountPercent != null) {
      emit(
        state.copyWith(
          appliedPromoCode: code,
          discountPercent: discountPercent,
          promoStatus: PromoStatus.applied,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        clearPromoCode: true,
        promoStatus: PromoStatus.invalid,
      ),
    );
  }
}
