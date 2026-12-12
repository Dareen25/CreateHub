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
  const SectionNavBar({this.selected, super.key});

  final DiscoverySection? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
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
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: section == selected
                      ? null
                      : () => context.go(RoutePath.section(section.routeKey)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 52,
                          height: 30,
                          decoration: BoxDecoration(
                            color: section == selected
                                ? (isDarkMode(context)
                                      ? AppColors.mint.withValues(alpha: 0.25)
                                      : AppColors.cream)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(
                            sectionIcon(section),
                            size: 22,
                            color: section == selected
                                ? accentColor(context)
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sectionTexts(l10n, section).navLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: section == selected
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
