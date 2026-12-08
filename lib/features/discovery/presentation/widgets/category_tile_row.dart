import 'package:flutter/material.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/discovery_models.dart';
import 'section_style.dart';

/// "Browse Supplies" row: square icon tiles + a "More" tile.
class CategoryTileRow extends StatelessWidget {
  const CategoryTileRow({
    required this.categories,
    required this.selectedId,
    required this.onSelect,
    super.key,
    this.maxVisible = 4,
  });

  final List<Category> categories;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final int maxVisible;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final hasMore = categories.length > maxVisible + 1;
    final visible = hasMore ? categories.take(maxVisible).toList() : categories;

    return SizedBox(
      height: 92,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          for (final category in visible)
            _Tile(
              icon: categoryIcon(category.id),
              label: category.name.of(lang),
              selected: selectedId == category.id,
              onTap: () => onSelect(category.id),
            ),
          if (hasMore)
            _Tile(
              icon: Icons.grid_view_rounded,
              label: l10n.moreLabel,
              selected: categories
                  .skip(maxVisible)
                  .any((category) => category.id == selectedId),
              onTap: () => _showAll(context, lang),
            ),
        ],
      ),
    );
  }

  Future<void> _showAll(BuildContext context, String lang) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final category in categories)
              ListTile(
                leading: Icon(categoryIcon(category.id)),
                title: Text(category.name.of(lang)),
                selected: category.id == selectedId,
                onTap: () => Navigator.of(sheetContext).pop(category.id),
              ),
          ],
        ),
      ),
    );
    if (picked != null) onSelect(picked);
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: SizedBox(
        width: 66,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: cardColor(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected
                        ? accentColor(context)
                        : cardBorderColor(context),
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Icon(
                  icon,
                  color: isDarkMode(context) ? AppColors.mint : AppColors.brown,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
