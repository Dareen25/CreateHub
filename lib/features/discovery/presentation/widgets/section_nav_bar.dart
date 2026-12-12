import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../core/router/route_path.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/discovery_logic.dart';
import 'section_style.dart';

/// Floating bottom bar with the three marketplace sections.
/// [selected] is null on Home, where no section is open.
class SectionNavBar extends StatelessWidget {
  const SectionNavBar({this.selected, this.profileSelected = false, super.key});

  final DiscoverySection? selected;
  final bool profileSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: cardColor(context),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: cardBorderColor(context)),
        ),
        child: Row(
          children: [
            for (final section in DiscoverySection.values)
              Expanded(
                child: _NavItem(
                  icon: sectionIcon(section),
                  label: sectionTexts(l10n, section).navLabel,
                  active: section == selected,
                  onTap: () => context.go(RoutePath.section(section.routeKey)),
                ),
              ),
            Expanded(
              child: _NavItem(
                icon: Icons.person_outline_rounded,
                label: l10n.profile,
                active: profileSelected,
                onTap: () => context.go(RoutePath.profileRoute),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: active ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 30,
              decoration: BoxDecoration(
                color: active
                    ? (isDarkMode(context)
                          ? AppColors.mint.withValues(alpha: 0.25)
                          : AppColors.cream)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                icon,
                size: 22,
                color: active
                    ? accentColor(context)
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}