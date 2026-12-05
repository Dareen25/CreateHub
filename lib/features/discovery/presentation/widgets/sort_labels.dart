import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/discovery_logic.dart';

String productSortLabel(AppLocalizations l10n, ProductSort sort) =>
    switch (sort) {
      ProductSort.featured => l10n.sortFeatured,
      ProductSort.priceLow => l10n.sortPriceLow,
      ProductSort.priceHigh => l10n.sortPriceHigh,
      ProductSort.rating => l10n.sortRating,
      ProductSort.nameAz => l10n.sortNameAz,
    };

String artworkSortLabel(AppLocalizations l10n, ArtworkSort sort) =>
    switch (sort) {
      ArtworkSort.featured => l10n.sortFeatured,
      ArtworkSort.priceLow => l10n.sortPriceLow,
      ArtworkSort.priceHigh => l10n.sortPriceHigh,
      ArtworkSort.titleAz => l10n.sortNameAz,
    };
