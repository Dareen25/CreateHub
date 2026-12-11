import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/cart_actions.dart';
import '../../data/discovery_models.dart';
import 'catalog_image.dart';
import 'price_text.dart';

// TODO(member 3): the real product / artwork details screens belong to
// "التفاصيل والتقييمات". When they exist, replace the body of these two
// functions with `context.push(...)` and delete the sheets below. Every card
// in the discovery feature goes through these two entry points only.

void openProduct(BuildContext context, Product product) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => _QuickView(
      title: product.name,
      images: product.imageUrls,
      description: product.description,
      canAdd: product.inStock,
      onAdd: () {
        final added = addProductToCart(sheetContext, product);
        if (added && sheetContext.mounted) Navigator.of(sheetContext).pop();
      },
      priceWidget: PriceText(
        price: product.effectivePrice,
        oldPrice: product.hasDiscount ? product.price : null,
      ),
      lines: [
        if (product.sellerName.isNotEmpty)
          (context2) =>
              AppLocalizations.of(context2)!.bySeller(product.sellerName),
        if (!product.inStock)
          (context2) => AppLocalizations.of(context2)!.outOfStock,
      ],
    ),
  );
}

void openArtwork(BuildContext context, Artwork artwork) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => _QuickView(
      title: artwork.title,
      images: [if (artwork.imageUrl != null) artwork.imageUrl!],
      description: artwork.description,
      canAdd: true,
      onAdd: () {
        final added = addArtworkToCart(sheetContext, artwork);
        if (added && sheetContext.mounted) Navigator.of(sheetContext).pop();
      },
      priceWidget: PriceText(price: artwork.price),
      lines: [
        if (artwork.artistName.isNotEmpty)
          (context2) =>
              AppLocalizations.of(context2)!.byArtist(artwork.artistName),
        if (artwork.size.isNotEmpty)
          (context2) =>
              AppLocalizations.of(context2)!.artworkSize(artwork.size),
      ],
    ),
  );
}

class _QuickView extends StatelessWidget {
  const _QuickView({
    required this.title,
    required this.images,
    required this.description,
    required this.priceWidget,
    required this.lines,
    required this.canAdd,
    required this.onAdd,
  });

  final LocalizedText title;
  final List<String> images;
  final LocalizedText description;
  final Widget priceWidget;
  final List<String Function(BuildContext)> lines;
  final bool canAdd;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final about = description.of(lang);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: images.length > 1
                    ? PageView(
                        children: [
                          for (final url in images) CatalogImage(url: url),
                        ],
                      )
                    : CatalogImage(url: images.firstOrNull),
              ),
            ),
            const SizedBox(height: 16),
            Text(title.of(lang), style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            for (final line in lines)
              Text(line(context), style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            priceWidget,
            if (about.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(about, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: canAdd ? onAdd : null,
                child: Text(
                  canAdd ? l10n.chatbotAddToCart : l10n.outOfStock,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
