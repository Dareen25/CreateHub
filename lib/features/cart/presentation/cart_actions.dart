import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../chatbot/models/chatbot_product.dart';
import '../../discovery/data/discovery_models.dart';
import '../domain/entities/cart_item.dart';
import 'cubit/cart_cubit.dart';

/// Adds a catalog product. Returns false when it is out of stock or already
/// at the available quantity.
bool addProductToCart(BuildContext context, Product product) {
  final l10n = AppLocalizations.of(context)!;
  if (!product.inStock) {
    _toast(context, l10n.outOfStock);
    return false;
  }

  final lang = Localizations.localeOf(context).languageCode;
  final added = context.read<CartCubit>().addItem(
    CartItem(
      id: product.id,
      title: product.name.of(lang),
      seller: _seller(product.sellerName),
      price: product.effectivePrice,
      imageUrl: product.mainImage,
      itemType: 'product',
      stock: product.stock,
    ),
  );
  _toast(context, added ? l10n.addedToCart : l10n.outOfStock);
  return added;
}

bool addArtworkToCart(BuildContext context, Artwork artwork) {
  final l10n = AppLocalizations.of(context)!;
  final lang = Localizations.localeOf(context).languageCode;
  final added = context.read<CartCubit>().addItem(
    CartItem(
      id: 'artwork:${artwork.id}',
      title: artwork.title.of(lang),
      seller: _seller(artwork.artistName),
      price: artwork.price,
      imageUrl: artwork.imageUrl,
      itemType: 'artwork',
      stock: 1,
      customizationNote: artwork.size.trim().isEmpty ? null : artwork.size,
    ),
  );
  _toast(context, added ? l10n.addedToCart : l10n.outOfStock);
  return added;
}

bool addChatbotProductToCart(BuildContext context, ChatbotProduct product) {
  final l10n = AppLocalizations.of(context)!;
  if (!product.inStock) {
    _toast(context, l10n.outOfStock);
    return false;
  }

  final isArabic = Localizations.localeOf(context).languageCode == 'ar';
  final title = isArabic && product.nameAr.trim().isNotEmpty
      ? product.nameAr.trim()
      : product.nameEn.trim();

  final added = context.read<CartCubit>().addItem(
    CartItem(
      id: product.id,
      title: title.isEmpty ? product.nameEn : title,
      seller: 'CreateHub',
      price: product.price,
      imageUrl: product.imageUrl.isEmpty ? null : product.imageUrl,
      //this is a workaround to differentiate between products and artworks in the cart, since both are stored as CartItem.
      // The prefix 'artwork:' is used for artworks,
      // while products have no prefix. This allows us to identify the type of item when displaying the cart or processing orders.
      itemType: product.id.startsWith('artwork:') ? 'artwork' : 'product',
      stock: product.stock,
    ),
  );
  _toast(context, added ? l10n.addedToCart : l10n.outOfStock);
  return added;
}

String _seller(String name) {
  final trimmed = name.trim();
  return trimmed.isEmpty ? 'CreateHub' : trimmed;
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
