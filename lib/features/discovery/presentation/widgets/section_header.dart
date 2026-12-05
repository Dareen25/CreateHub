import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'mini_buttons.dart';
import 'section_style.dart';

/// Coloured, rounded header of a section page: back + cart, search field,
/// title, subtitle and an optional tab switch.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.color,
    required this.title,
    required this.subtitle,
    required this.searchHint,
    required this.searchController,
    required this.onSearchChanged,
    required this.onBack,
    required this.onCart,
    this.searchSuffix,
    this.tabs,
    super.key,
  });

  final Color color;
  final String title;
  final String subtitle;
  final String searchHint;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onBack;
  final VoidCallback onCart;
  final Widget? searchSuffix;
  final Widget? tabs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final top = MediaQuery.paddingOf(context).top;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: EdgeInsets.fromLTRB(20, top + 10, 20, 18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onBack,
                size: 42,
              ),
              CircleIconButton(
                icon: Icons.shopping_cart_outlined,
                tooltip: l10n.cart,
                onPressed: onCart,
                size: 42,
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: searchHint,
              hintStyle: theme.textTheme.bodySmall,
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: searchSuffix,
              filled: true,
              fillColor: cardColor(context),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: theme.textTheme.bodySmall),
          if (tabs != null) ...[const SizedBox(height: 16), tabs!],
        ],
      ),
    );
  }
}
