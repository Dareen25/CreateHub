import 'package:createhub/features/discovery/presentation/widgets/section_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_path.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/cubit/session_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/pill_segmented.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    required this.user,
    this.cartCount = 0,
    this.latestOrderLabel,
    this.favoritesCount,
    super.key,
  });

  final AuthUser user;

  /// Wire these to your cart / orders / favorites state.
  final int cartCount;
  final String? latestOrderLabel; // e.g. "#CH-2026-8419 · Preparing"
  final int? favoritesCount;

  String get _name {
    final n = user.displayName?.trim();
    return (n != null && n.isNotEmpty) ? n : user.email.split('@').first;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      bottomNavigationBar: const SectionNavBar(profileSelected: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                if (context.canPop())
                  _CircleButton(
                    icon: Icons.arrow_back,
                    onPressed: () => context.pop(),
                  ),
                const Spacer(),
                Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text('$cartCount'),
                  child: _CircleButton(
                    icon: Icons.shopping_cart_outlined,
                    onPressed: () => context.push(RoutePath.cartRoute),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: scheme.surfaceContainerHighest,
                  child: Text(
                    _name.characters.first.toUpperCase(),
                    style: text.titleLarge,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => context.push(RoutePath.editProfileRoute),
                  child: Text(l10n.editProfile),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _Card(
              child: Column(
                children: [
                  _Tile(
                    icon: Icons.local_shipping_outlined,
                    tint: scheme.surfaceContainerHighest,
                    title: l10n.myOrders,
                    subtitle: latestOrderLabel,
                    onTap: () => context.push(RoutePath.ordersRoute),
                  ),
                  const Divider(height: 1),
                  _Tile(
                    icon: Icons.favorite_border,
                    tint: scheme.errorContainer,
                    title: l10n.favorites,
                    subtitle: favoritesCount == null
                        ? null
                        : l10n.favoritesSaved(favoritesCount!),
                    onTap: () => context.push(RoutePath.favoritesRoute),
                  ),
                  const Divider(height: 1),
                  _Tile(
                    icon: Icons.storefront_outlined,
                    tint: scheme.tertiaryContainer,
                    title: l10n.sellerStudio,
                    subtitle: l10n.sellerStudioSubtitle,
                    onTap: () => context.push(RoutePath.sellerStudioRoute),
                  ),
                  const Divider(height: 1),
                  _Tile(
                    icon: Icons.help_outline,
                    tint: scheme.surfaceContainerHighest,
                    title: l10n.helpFaq,
                    onTap: () => context.push(RoutePath.helpRoute),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _Card(
              padding: const EdgeInsets.all(20),
              child: BlocBuilder<SettingsCubit, SettingsState>(
                builder: (context, s) {
                  final settings = context.read<SettingsCubit>();
                  final label = text.labelLarge
                      ?.copyWith(color: scheme.onSurfaceVariant);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.appPreferences,
                        style: text.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 16),
                      Text(l10n.themeLabel, style: label),
                      const SizedBox(height: 8),
                      PillSegmented<ThemeMode>(
                        selected: s.themeMode,
                        onChanged: settings.setThemeMode,
                        options: [
                          PillOption(ThemeMode.light, l10n.themeLight),
                          PillOption(ThemeMode.dark, l10n.themeDark),
                          PillOption(ThemeMode.system, l10n.themeSystem),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(l10n.languageLabel, style: label),
                      const SizedBox(height: 8),
                      PillSegmented<String>(
                        selected: s.locale.languageCode,
                        onChanged: (code) => settings.setLocale(Locale(code)),
                        options: const [
                          PillOption('en', 'English (LTR)'),
                          PillOption('ar', 'العربية (RTL)'),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => context.read<SessionCubit>().signOut(),
              icon: const Icon(Icons.logout),
              label: Text(l10n.logOut),
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.error,
                minimumSize: const Size.fromHeight(56),
                shape: const StadiumBorder(),
                side: BorderSide(color: scheme.outlineVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = EdgeInsets.zero});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: child,
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.tint,
    required this.title,
    required this.onTap,
    this.subtitle,
  });
  final IconData icon;
  final Color tint;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: tint,
              child: Icon(icon, size: 22, color: scheme.onSurface),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style:
                        text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: text.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onPressed});
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      shape: CircleBorder(side: BorderSide(color: scheme.outlineVariant)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox.square(dimension: 52, child: Icon(icon)),
      ),
    );
  }
}
