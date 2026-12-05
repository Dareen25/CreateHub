import 'package:flutter/material.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/discovery_logic.dart';

bool isDarkMode(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// Black button in light mode, mint in dark mode (as in the design).
Color accentColor(BuildContext context) =>
    isDarkMode(context) ? AppColors.mint : AppColors.primary;

Color onAccentColor(BuildContext context) =>
    isDarkMode(context) ? AppColors.primary : AppColors.white;

/// White card in light mode, slightly raised dark card in dark mode.
Color cardColor(BuildContext context) =>
    isDarkMode(context) ? const Color(0xFF222426) : AppColors.white;

Color cardBorderColor(BuildContext context) =>
    isDarkMode(context) ? const Color(0xFF2E3033) : AppColors.cardBorder;

/// Pastel header colour of a section; muted towards the background in dark.
Color sectionColor(
  BuildContext context,
  DiscoverySection section, {
  bool gallery = false,
}) {
  final base = gallery
      ? AppColors.mint
      : switch (section) {
          DiscoverySection.artists => AppColors.lavender,
          DiscoverySection.diyMakers => AppColors.yellow,
          DiscoverySection.handmade => AppColors.peach,
        };
  return isDarkMode(context)
      ? Color.lerp(base, AppColors.backgroundDark, 0.75)!
      : base;
}

IconData sectionIcon(DiscoverySection section) => switch (section) {
  DiscoverySection.artists => Icons.brush_outlined,
  DiscoverySection.diyMakers => Icons.construction_outlined,
  DiscoverySection.handmade => Icons.card_giftcard_outlined,
};

/// All the per-section copy from the design.
class SectionTexts {
  const SectionTexts({
    required this.title,
    required this.cardSubtitle,
    required this.pageSubtitle,
    required this.searchHint,
    required this.browseTitle,
    required this.gridTitle,
    required this.navLabel,
  });

  final String title;
  final String cardSubtitle;
  final String pageSubtitle;
  final String searchHint;
  final String browseTitle;
  final String gridTitle;
  final String navLabel;
}

SectionTexts sectionTexts(AppLocalizations l10n, DiscoverySection section) =>
    switch (section) {
      DiscoverySection.artists => SectionTexts(
        title: l10n.artistsCardTitle,
        cardSubtitle: l10n.artistsCardSubtitle,
        pageSubtitle: l10n.artistsPageSubtitle,
        searchHint: l10n.artistsSearchHint,
        browseTitle: l10n.artistsBrowse,
        gridTitle: l10n.artistsGrid,
        navLabel: l10n.navArtists,
      ),
      DiscoverySection.diyMakers => SectionTexts(
        title: l10n.diyCardTitle,
        cardSubtitle: l10n.diyCardSubtitle,
        pageSubtitle: l10n.diyPageSubtitle,
        searchHint: l10n.diySearchHint,
        browseTitle: l10n.diyBrowse,
        gridTitle: l10n.diyGrid,
        navLabel: l10n.navDiy,
      ),
      DiscoverySection.handmade => SectionTexts(
        title: l10n.handmadeCardTitle,
        cardSubtitle: l10n.handmadeCardSubtitle,
        pageSubtitle: l10n.handmadePageSubtitle,
        searchHint: l10n.handmadeSearchHint,
        browseTitle: l10n.handmadeBrowse,
        gridTitle: l10n.handmadeGrid,
        navLabel: l10n.navHandmade,
      ),
    };

/// Icon for a category document id (falls back to a generic icon).
IconData categoryIcon(String id) {
  final key = id.toLowerCase();
  bool has(String part) => key.contains(part);
  if (has('digital')) return Icons.draw_outlined;
  if (has('paint')) return Icons.palette_outlined;
  if (has('brush')) return Icons.brush_outlined;
  if (has('sketch') || has('pencil')) return Icons.edit_outlined;
  if (has('canvas')) return Icons.crop_portrait;
  if (has('material')) return Icons.layers_outlined;
  if (has('supplies') || has('tool')) return Icons.hardware_outlined;
  if (has('electronic')) return Icons.memory_outlined;
  if (has('kit')) return Icons.inventory_2_outlined;
  if (has('decor')) return Icons.chair_outlined;
  if (has('plant')) return Icons.local_florist_outlined;
  if (has('box')) return Icons.redeem_outlined;
  if (has('custom')) return Icons.auto_fix_high_outlined;
  if (has('gift') || has('handmade')) return Icons.volunteer_activism_outlined;
  return Icons.category_outlined;
}
