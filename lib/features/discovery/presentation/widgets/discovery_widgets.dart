import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/discovery_cubit.dart';
import '../../data/discovery_models.dart';
import '../discovery_style.dart';

class CartButton extends StatelessWidget {
  const CartButton({super.key, this.light = false});
  final bool light;
  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return ValueListenableBuilder<int>(
      valueListenable: DiscoveryHooks.cartCount,
      builder: (_, n, _) => GestureDetector(
        onTap: () => DiscoveryHooks.cartTap(context),
        child: Stack(clipBehavior: Clip.none, children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: dark ? DC.ink : Colors.white,
            child: Icon(Icons.shopping_cart_outlined, size: 20, color: dark ? Colors.white : DC.ink),
          ),
          if (n > 0)
            Positioned(
              top: -2,
              right: -2,
              child: CircleAvatar(radius: 8, backgroundColor: DC.red, child: Text('$n', style: const TextStyle(fontSize: 9, color: Colors.white))),
            ),
        ]),
      ),
    );
  }
}

class FakeSearchBar extends StatelessWidget {
  const FakeSearchBar({super.key, required this.hint, required this.onTap});
  final String hint;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: dark ? DC.ink : Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Icon(Icons.search, size: 20, color: dark ? Colors.white70 : Colors.black54),
          const SizedBox(width: 10),
          Expanded(child: Text(hint, style: TextStyle(fontSize: 13, color: dark ? Colors.white60 : Colors.black45), overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}

class CategoryIcon extends StatelessWidget {
  const CategoryIcon({super.key, required this.icon, required this.label, this.selected = false, required this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 62,
        child: Column(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: selected ? DC.mint : (dark ? DC.darkCard : Colors.white),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: dark ? Colors.white12 : Colors.black12),
            ),
            child: Icon(icon, size: 22, color: selected ? DC.ink : (dark ? Colors.white : DC.ink)),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      ),
    );
  }
}

class ChipPill extends StatelessWidget {
  const ChipPill({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? (dark ? DC.mint : DC.ink) : (dark ? DC.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: dark ? Colors.white12 : Colors.black12),
          ),
          child: Text(label,
              style: TextStyle(fontSize: 12, color: selected ? (dark ? DC.ink : Colors.white) : (dark ? Colors.white : DC.ink))),
        ),
      ),
    );
  }
}

class ImageBox extends StatelessWidget {
  const ImageBox({super.key, this.url, required this.children});
  final String? url;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF2E2D2B) : const Color(0xFFF1ECE6),
          borderRadius: BorderRadius.circular(14),
          image: url == null ? null : DecorationImage(image: imageProviderFor(url!), fit: BoxFit.cover),
        ),
        child: Stack(children: children),
      ),
    );
  }
}

class HeartButton extends StatelessWidget {
  const HeartButton({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DiscoveryCubit>();
    final fav = context.select((DiscoveryCubit c) => c.state.data!.favoriteIds.contains(id));
    return PositionedDirectional(
      top: 8,
      end: 8,
      child: GestureDetector(
        onTap: () => cubit.toggleFavorite(id),
        child: CircleAvatar(
          radius: 14,
          backgroundColor: isDark(context) ? DC.ink : Colors.white,
          child: Icon(fav ? Icons.favorite : Icons.favorite_border, size: 15, color: fav ? DC.red : (isDark(context) ? Colors.white : DC.ink)),
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.section});
  final Product product;
  final Section section;
  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final p = product;
    final accent = dark ? DC.mint : DC.ink;
    return GestureDetector(
      onTap: () => DiscoveryHooks.productTap(context, p),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: dark ? DC.darkCard : DC.lightCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: dark ? Colors.white10 : Colors.black12),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ImageBox(url: p.imageUrl, children: [
            if (p.discountPercent > 0)
              PositionedDirectional(
                top: 8,
                start: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: DC.red, borderRadius: BorderRadius.circular(6)),
                  child: Text('-${p.discountPercent}%', style: const TextStyle(color: Colors.white, fontSize: 10)),
                ),
              ),
            HeartButton(id: p.id),
            if (!p.inStock)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14)),
                  alignment: Alignment.center,
                  child: Text(tr(context, 'Out of Stock', 'نفدت الكمية'), style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ),
          ]),
          const SizedBox(height: 8),
          Text(tr(context, p.nameEn, p.nameAr), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
          const SizedBox(height: 2),
          Text('${tr(context, 'by', 'بواسطة')} ${p.sellerName}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          if (p.ratingCount > 0) ...[
            const SizedBox(height: 2),
            Row(children: [
              const Icon(Icons.star, size: 12, color: Color(0xFFE6B54A)),
              const SizedBox(width: 3),
              Text('${p.ratingAvg} (${p.ratingCount})', style: const TextStyle(fontSize: 10)),
            ]),
          ],
          const Spacer(),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(egp(context, p.price), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            GestureDetector(
              onTap: p.inStock ? () => DiscoveryHooks.addToCart(context, p) : null,
              child: CircleAvatar(
                radius: 14,
                backgroundColor: p.inStock ? accent : Colors.grey,
                child: Icon(Icons.add, size: 16, color: dark ? DC.ink : Colors.white),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class ArtworkCard extends StatelessWidget {
  const ArtworkCard({super.key, required this.art});
  final Artwork art;
  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return GestureDetector(
      onTap: () => DiscoveryHooks.artworkTap(context, art),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: dark ? DC.darkCard : DC.lightCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: dark ? Colors.white10 : Colors.black12),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ImageBox(url: art.imageUrl, children: [HeartButton(id: art.id)]),
          const SizedBox(height: 8),
          Text(tr(context, art.titleEn, art.titleAr), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
          const SizedBox(height: 2),
          Text('${tr(context, 'by', 'بواسطة')} ${art.artistName}',
              maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, decoration: TextDecoration.underline)),
          const Spacer(),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(egp(context, art.price), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            CircleAvatar(radius: 14, backgroundColor: dark ? DC.mint : DC.ink, child: Icon(Icons.add, size: 16, color: dark ? DC.ink : Colors.white)),
          ]),
        ]),
      ),
    );
  }
}

SliverGrid productGrid(BuildContext context, List<Product> items, Section? section) => SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.62),
      delegate: SliverChildBuilderDelegate((_, i) => ProductCard(product: items[i], section: items[i].section), childCount: items.length),
    );

class SectionNavBar extends StatelessWidget {
  const SectionNavBar({super.key, this.current, required this.onTap});
  final Section? current;
  final void Function(Section) onTap;
  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final items = [
      (Section.artists, Icons.brush_outlined, tr(context, 'Artists', 'الفنانون')),
      (Section.diy, Icons.hardware_outlined, tr(context, 'DIY', 'اصنعها')),
      (Section.handmade, Icons.redeem_outlined, tr(context, 'Handmade', 'هاند ميد')),
    ];
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: dark ? DC.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: dark ? Colors.white10 : Colors.black12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (final it in items)
              GestureDetector(
                onTap: () => onTap(it.$1),
                behavior: HitTestBehavior.opaque,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
                    decoration: BoxDecoration(
                      color: current == it.$1 ? (dark ? Colors.white12 : Colors.black.withValues(alpha: 0.07)) : null,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(it.$2, size: 20),
                  ),
                  Text(it.$3, style: const TextStyle(fontSize: 10)),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}


/// Shown when loading fails: message (with the technical reason in debug builds) + Retry.
class DiscoveryErrorView extends StatelessWidget {
  const DiscoveryErrorView({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_outlined, size: 44, color: Colors.grey),
            const SizedBox(height: 12),
            SelectableText(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text(tr(context, 'Retry', 'إعادة المحاولة'))),
          ]),
        ),
      );
}
