import 'dart:convert';
import 'dart:typed_data';

import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/core/constants/font_manager.dart';
import 'package:createhub/core/router/route_path.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/discovery_models.dart';

/// Discovery colors. Light colors come from the team's AppColors (same as Figma).
class DC {
  static const mint = AppColors.mint;
  static const ink = AppColors.backgroundDark;
  static const cream = AppColors.background;
  static const darkCard = Color(0xFF232426);
  static const lightCard = AppColors.white;
  static const red = AppColors.coral;

  static Color section(Section s, bool dark, {bool gallery = false}) {
    if (gallery) return dark ? const Color(0xFF2F3E3D) : AppColors.mint;
    switch (s) {
      case Section.artists:
        return dark ? const Color(0xFF3A3F4D) : AppColors.lavender;
      case Section.diy:
        return dark ? const Color(0xFF4A4332) : AppColors.yellow;
      case Section.handmade:
        return dark ? const Color(0xFF433B38) : AppColors.peach;
    }
  }
}

final Map<String, Uint8List> _inlineImageCache = {};

/// Product/artwork images are either normal links or inline `data:image/...;base64,` strings
/// (used because Cloud Storage needs the paid Blaze plan).
ImageProvider imageProviderFor(String url) {
  if (url.startsWith('data:image')) {
    final bytes = _inlineImageCache.putIfAbsent(url, () => base64Decode(url.substring(url.indexOf(',') + 1)));
    return MemoryImage(bytes);
  }
  return NetworkImage(url);
}

bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
bool isAr(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String tr(BuildContext c, String en, String ar) => isAr(c) ? ar : en;

String egp(BuildContext c, double p) {
  final s = p.round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return isAr(c) ? '$b ج.م' : 'EGP $b';
}

/// Applies the team font (BalooThambi2) to everything inside [child].
Widget discoveryThemed(BuildContext context, Widget child) {
  final t = Theme.of(context);
  return Theme(
    data: t.copyWith(textTheme: t.textTheme.apply(fontFamily: FontConstants.balooThambi2)),
    child: child,
  );
}

/// Connect other members' screens here. Defaults work without them.
class DiscoveryHooks {
  static void Function(BuildContext, Product)? onProductTap;
  static void Function(BuildContext, Artwork)? onArtworkTap;
  static void Function(BuildContext, Product)? onAddToCart;
  static void Function(BuildContext)? onCartTap;
  static void Function(BuildContext)? onFavoritesTap;
  static void Function(BuildContext)? onNotificationsTap;
  static void Function(BuildContext)? onChatbotTap;
  static final ValueNotifier<int> cartCount = ValueNotifier<int>(0);

  static void _soon(BuildContext c, String en, String ar) {
    final m = ScaffoldMessenger.maybeOf(c);
    m?.hideCurrentSnackBar();
    m?.showSnackBar(SnackBar(content: Text(tr(c, en, ar)), duration: const Duration(milliseconds: 1400)));
  }

  static void productTap(BuildContext c, Product p) =>
      onProductTap != null ? onProductTap!(c, p) : _soon(c, 'Product details are coming soon', 'تفاصيل المنتج قريباً');
  static void artworkTap(BuildContext c, Artwork a) =>
      onArtworkTap != null ? onArtworkTap!(c, a) : _soon(c, 'Artwork details are coming soon', 'تفاصيل العمل الفني قريباً');
  static void addToCart(BuildContext c, Product p) =>
      onAddToCart != null ? onAddToCart!(c, p) : _soon(c, 'Cart is not connected yet', 'السلة غير متصلة بعد');
  static void cartTap(BuildContext c) => onCartTap != null ? onCartTap!(c) : c.go(RoutePath.cartRoute);
}
