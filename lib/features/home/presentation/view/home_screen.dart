import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/di/di.dart';
import '../../../../core/constants/color_manager.dart';
import '../../../../core/router/route_path.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../discovery/data/discovery_models.dart';
import '../../../discovery/domain/discovery_logic.dart';
import '../../../discovery/presentation/cubit/discovery_cubit.dart';
import '../../../discovery/presentation/cubit/discovery_state.dart';
import '../../../discovery/presentation/pages/product_search_screen.dart';
import '../../../discovery/presentation/widgets/catalog_chip.dart';
import '../../../discovery/presentation/widgets/catalog_message.dart';
import '../../../discovery/presentation/widgets/catalog_quick_view.dart';
import '../../../discovery/presentation/widgets/mini_buttons.dart';
import '../../../discovery/presentation/widgets/product_card.dart';
import '../../../discovery/presentation/widgets/section_nav_bar.dart';
import '../../../discovery/presentation/widgets/section_style.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DiscoveryCubit _cubit = getIt<DiscoveryCubit>();
  String? _categoryId;

  @override
  void initState() {
    super.initState();
    _cubit.load();
  }

  void _openSearch({bool autofocus = false}) => context.push(
    RoutePath.searchRoute,
    extra: ProductSearchArgs(autofocus: autofocus),
  );

  void _openSection(DiscoverySection section) =>
      context.go(RoutePath.section(section.routeKey));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      bottomNavigationBar: const SectionNavBar(),

      // AI chatbot floating action button.
      floatingActionButton: FloatingActionButton(
        heroTag: 'chatbot_fab',
        onPressed: () => context.push(RoutePath.chatbotRoute),
        tooltip: l10n.aiAssistant,
        backgroundColor: accentColor(context),
        foregroundColor: onAccentColor(context),
        shape: const CircleBorder(),
        child: const Icon(Icons.smart_toy_outlined, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      body: SafeArea(
        bottom: false,
        child: BlocBuilder<DiscoveryCubit, DiscoveryState>(
          bloc: _cubit,
          builder: (context, state) {
            final lang = Localizations.localeOf(context).languageCode;
            final chips = _chipCategories(state.tree);
            final featured = applyProductQuery(
              state.products,
              state.tree,
              ProductQuery(categoryId: _categoryId),
              languageCode: lang,
            ).take(8).toList();

            return RefreshIndicator(
              onRefresh: () => _cubit.load(force: true),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _TopBar(
                            onProfile: () =>
                                context.push(RoutePath.profileRoute),
                            onCart: () => context.push(RoutePath.cartRoute),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            readOnly: true,
                            onTap: () => _openSearch(autofocus: true),
                            decoration: InputDecoration(
                              hintText: l10n.searchHint,
                              prefixIcon: const Icon(Icons.search, size: 20),
                              filled: true,
                              fillColor: cardColor(context),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: cardBorderColor(context),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: cardBorderColor(context),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _Hero(onShopNow: _openSearch),
                          const SizedBox(height: 22),
                          _SectionTitle(
                            title: l10n.categoriesTitle,
                            onSeeAll: _openSearch,
                          ),
                          const SizedBox(height: 12),
                          _SectionCards(onOpen: _openSection),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                  if (chips.isNotEmpty)
                    SliverToBoxAdapter(
                      child: ChipRow(
                        chips: [
                          CatalogChip(
                            label: l10n.allLabel,
                            selected: _categoryId == null,
                            onTap: () => setState(() => _categoryId = null),
                          ),
                          for (final category in chips)
                            CatalogChip(
                              label: category.name.of(lang),
                              selected: _categoryId == category.id,
                              onTap: () =>
                                  setState(() => _categoryId = category.id),
                            ),
                        ],
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    sliver: SliverToBoxAdapter(
                      child: _SectionTitle(
                        title: l10n.featuredCreations,
                        onSeeAll: _openSearch,
                      ),
                    ),
                  ),
                  ..._featuredSlivers(context, state, featured),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Up to two subcategories per section, for the chip row.
  List<Category> _chipCategories(CategoryTree tree) => [
    for (final section in DiscoverySection.values)
      ...tree.subcategoriesOf(section).take(2),
  ];

  List<Widget> _featuredSlivers(
    BuildContext context,
    DiscoveryState state,
    List<Product> featured,
  ) {
    final l10n = AppLocalizations.of(context)!;

    if (state.isLoading && !state.hasData) {
      return const [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
      ];
    }

    if (state.status == DiscoveryStatus.failure && !state.hasData) {
      return [
        SliverToBoxAdapter(
          child: SizedBox(
            height: 260,
            child: CatalogMessage(
              icon: Icons.cloud_off_outlined,
              title: state.errorCode == 'permission-denied'
                  ? l10n.discoveryPermissionDenied
                  : l10n.discoveryLoadError,
              actionLabel: l10n.retry,
              onAction: () => _cubit.load(force: true),
            ),
          ),
        ),
      ];
    }

    if (featured.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: SizedBox(
            height: 200,
            child: CatalogMessage(
              icon: Icons.search_off_rounded,
              title: l10n.noResults,
            ),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 240,
            childAspectRatio: 0.62,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) => ProductCard(
              key: ValueKey(featured[index].id),
              product: featured[index],
              onTap: () => openProduct(context, featured[index]),
            ),
            childCount: featured.length,
          ),
        ),
      ),
    ];
  }
}

/// Logo + name on one side, quick actions on the other.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.onProfile, required this.onCart});

  final VoidCallback onProfile;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        // TODO(member 1): replace with the real profile entry point.
        GestureDetector(
          onTap: onProfile,
          child: CircleAvatar(
            radius: 19,
            backgroundColor: accentColor(context),
            child: Icon(
              Icons.palette_outlined,
              size: 20,
              color: onAccentColor(context),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            l10n.appTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        // TODO(member 6): favorites, AI chatbot and notifications screens.
        CircleIconButton(
          icon: Icons.favorite_border_rounded,
          tooltip: l10n.favorites,
          onPressed: () => context.push(RoutePath.favoritesRoute),
          size: 36,
        ),
        const SizedBox(width: 6),
        // Open the AI chatbot screen.
        CircleIconButton(
          icon: Icons.auto_awesome_outlined,
          tooltip: l10n.aiAssistant,
          onPressed: () => context.push(RoutePath.chatbotRoute),
          size: 36,
        ),

        const SizedBox(width: 6),

        CircleIconButton(
          icon: Icons.notifications_none_rounded,
          tooltip: l10n.notifications,
          onPressed: () {},
          size: 36,
        ),

        const SizedBox(width: 6),

        CircleIconButton(
          icon: Icons.shopping_cart_outlined,
          tooltip: l10n.cart,
          onPressed: onCart,
          size: 36,
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onShopNow});

  final VoidCallback onShopNow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDarkMode(context) ? cardColor(context) : AppColors.cream,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.heroTitle,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.heroSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: accentColor(context),
              foregroundColor: onAccentColor(context),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 22),
            ),
            onPressed: onShopNow,
            child: Text(l10n.shopNow),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.onSeeAll});

  final String title;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        GestureDetector(
          onTap: onSeeAll,
          child: Text(
            l10n.seeAll,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Big Artists card + two half cards (DIY, Handmade).
class _SectionCards extends StatelessWidget {
  const _SectionCards({required this.onOpen});

  final ValueChanged<DiscoverySection> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final artists = sectionTexts(l10n, DiscoverySection.artists);
    return Column(
      children: [
        _SectionCard(
          section: DiscoverySection.artists,
          wide: true,
          title: artists.title,
          subtitle: artists.cardSubtitle,
          onTap: () => onOpen(DiscoverySection.artists),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final section in [
              DiscoverySection.diyMakers,
              DiscoverySection.handmade,
            ]) ...[
              Expanded(
                child: _SectionCard(
                  section: section,
                  title: sectionTexts(l10n, section).title,
                  subtitle: sectionTexts(l10n, section).cardSubtitle,
                  onTap: () => onOpen(section),
                ),
              ),
              if (section == DiscoverySection.diyMakers)
                const SizedBox(width: 12),
            ],
          ],
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.section,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.wide = false,
  });

  final DiscoverySection section;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = CircleAvatar(
      radius: wide ? 22 : 19,
      backgroundColor: isDarkMode(context)
          ? Colors.black.withValues(alpha: 0.35)
          : AppColors.white.withValues(alpha: 0.85),
      child: Icon(
        sectionIcon(section),
        size: 20,
        color: theme.colorScheme.onSurface,
      ),
    );
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall,
        ),
      ],
    );

    return Material(
      color: sectionColor(context, section),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: wide
              ? Row(
                  children: [
                    Expanded(child: texts),
                    const SizedBox(width: 12),
                    icon,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [icon, const SizedBox(height: 22), texts],
                ),
        ),
      ),
    );
  }
}
