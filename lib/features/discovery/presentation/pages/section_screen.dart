import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/di/di.dart';
import '../../../../core/router/route_path.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/discovery_logic.dart';
import '../cubit/discovery_cubit.dart';
import '../cubit/discovery_state.dart';
import '../widgets/artwork_card.dart';
import '../widgets/catalog_chip.dart';
import '../widgets/catalog_message.dart';
import '../widgets/catalog_quick_view.dart';
import '../widgets/category_tile_row.dart';
import '../widgets/product_card.dart';
import '../widgets/product_filter_sheet.dart';
import '../widgets/section_header.dart';
import '../widgets/section_nav_bar.dart';
import '../widgets/section_style.dart';
import '../widgets/segmented_tabs.dart';
import '../widgets/sort_labels.dart';

/// One marketplace section: coloured header, category tiles and a product
/// grid. The Artists section also has the "Artists' Gallery" tab.
class SectionScreen extends StatefulWidget {
  const SectionScreen({required this.section, super.key});

  final DiscoverySection section;

  @override
  State<SectionScreen> createState() => _SectionScreenState();
}

class _SectionScreenState extends State<SectionScreen> {
  final DiscoveryCubit _cubit = getIt<DiscoveryCubit>();
  final TextEditingController _search = TextEditingController();
  late ProductQuery _query;
  ArtworkQuery _artQuery = const ArtworkQuery();
  bool _gallery = false;

  bool get _hasGallery => widget.section == DiscoverySection.artists;

  @override
  void initState() {
    super.initState();
    _query = ProductQuery(section: widget.section);
    _cubit.load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setText(String text) => setState(() {
    _query = _query.copyWith(text: text);
    _artQuery = _artQuery.copyWith(text: text);
  });

  void _setTab(int index) {
    _search.clear();
    setState(() {
      _gallery = index == 1;
      _query = ProductQuery(section: widget.section);
      _artQuery = const ArtworkQuery();
    });
  }

  Future<void> _openFilters() async {
    final result = await showProductFilterSheet(context, _query);
    if (result != null && mounted) setState(() => _query = result);
  }

  void _toggleCategory(String id) => setState(() {
    _query = _query.categoryId == id
        ? _query.copyWith(clearCategory: true)
        : _query.copyWith(categoryId: id);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final texts = sectionTexts(l10n, widget.section);

    return Scaffold(
      bottomNavigationBar: SectionNavBar(selected: widget.section),
      body: BlocBuilder<DiscoveryCubit, DiscoveryState>(
        bloc: _cubit,
        builder: (context, state) {
          final header = SectionHeader(
            color: sectionColor(context, widget.section, gallery: _gallery),
            title: _gallery ? l10n.artistsGallery : texts.title,
            subtitle: _gallery ? l10n.gallerySubtitle : texts.pageSubtitle,
            searchHint: _gallery ? l10n.galleryHint : texts.searchHint,
            searchController: _search,
            onSearchChanged: _setText,
            onBack: () => context.go(RoutePath.homeRoute),
            onCart: () => context.push(RoutePath.cartRoute),
            searchSuffix: _gallery ? _sortMenu(l10n) : _filterButton(l10n),
            tabs: _hasGallery
                ? SegmentedTabs(
                    labels: [l10n.tabArtSupplies, l10n.artistsGallery],
                    selectedIndex: _gallery ? 1 : 0,
                    onChanged: _setTab,
                  )
                : null,
          );

          return RefreshIndicator(
            displacement: 80,
            onRefresh: () => _cubit.load(force: true),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: header),
                ..._gallery
                    ? _gallerySlivers(context, state, lang)
                    : _productSlivers(context, state, lang, texts),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _filterButton(AppLocalizations l10n) => IconButton(
    tooltip: l10n.filters,
    onPressed: _openFilters,
    icon: Badge(
      isLabelVisible: _query.hasActiveFilters,
      child: const Icon(Icons.tune_rounded, size: 20),
    ),
  );

  Widget _sortMenu(AppLocalizations l10n) => PopupMenuButton<ArtworkSort>(
    tooltip: l10n.sortBy,
    icon: const Icon(Icons.sort_rounded, size: 20),
    initialValue: _artQuery.sort,
    onSelected: (sort) =>
        setState(() => _artQuery = _artQuery.copyWith(sort: sort)),
    itemBuilder: (_) => [
      for (final sort in ArtworkSort.values)
        PopupMenuItem(value: sort, child: Text(artworkSortLabel(l10n, sort))),
    ],
  );

  Widget _status(
    BuildContext context,
    DiscoveryState state, {
    required bool hasItems,
  }) {
    final l10n = AppLocalizations.of(context)!;
    if (state.isLoading && !hasItems) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.status == DiscoveryStatus.failure && !state.hasData) {
      return SizedBox(
        height: 280,
        child: CatalogMessage(
          icon: Icons.cloud_off_outlined,
          title: state.errorCode == 'permission-denied'
              ? l10n.discoveryPermissionDenied
              : l10n.discoveryLoadError,
          actionLabel: l10n.retry,
          onAction: () => _cubit.load(force: true),
        ),
      );
    }
    return SizedBox(
      height: 260,
      child: CatalogMessage(
        icon: Icons.search_off_rounded,
        title: l10n.noResults,
        message: l10n.noResultsHint,
      ),
    );
  }

  Widget _titleRow(BuildContext context, String title, {int? count}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (count != null)
            Text(
              AppLocalizations.of(context)!.itemsCount(count),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _productSlivers(
    BuildContext context,
    DiscoveryState state,
    String lang,
    SectionTexts texts,
  ) {
    final subcategories = state.tree.subcategoriesOf(widget.section);
    final results = applyProductQuery(
      state.products,
      state.tree,
      _query,
      languageCode: lang,
    );

    return [
      if (subcategories.isNotEmpty) ...[
        SliverToBoxAdapter(child: _titleRow(context, texts.browseTitle)),
        SliverToBoxAdapter(
          child: CategoryTileRow(
            categories: subcategories,
            selectedId: _query.categoryId,
            onSelect: _toggleCategory,
          ),
        ),
      ],
      SliverToBoxAdapter(
        child: _titleRow(context, texts.gridTitle, count: results.length),
      ),
      if (results.isEmpty)
        SliverToBoxAdapter(
          child: _status(context, state, hasItems: state.products.isNotEmpty),
        )
      else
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
                key: ValueKey(results[index].id),
                product: results[index],
                onTap: () => openProduct(context, results[index]),
              ),
              childCount: results.length,
            ),
          ),
        ),
    ];
  }

  List<Widget> _gallerySlivers(
    BuildContext context,
    DiscoveryState state,
    String lang,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final results = applyArtworkQuery(
      state.artworks,
      _artQuery,
      languageCode: lang,
    );
    final types = artworkTypes(state.artworks);

    String typeLabel(String type) {
      final fromCategory = state.tree.byId(type)?.name.of(lang);
      if (fromCategory != null && fromCategory.isNotEmpty) {
        return fromCategory;
      }
      final spaced = type.replaceAll('_', ' ');
      return spaced[0].toUpperCase() + spaced.substring(1);
    }

    return [
      if (types.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 18),
            child: ChipRow(
              chips: [
                CatalogChip(
                  label: l10n.allLabel,
                  selected: _artQuery.type == null,
                  onTap: () => setState(
                    () => _artQuery = _artQuery.copyWith(clearType: true),
                  ),
                ),
                for (final type in types)
                  CatalogChip(
                    label: typeLabel(type),
                    selected: _artQuery.type == type,
                    onTap: () => setState(
                      () => _artQuery = _artQuery.copyWith(type: type),
                    ),
                  ),
              ],
            ),
          ),
        ),
      const SliverToBoxAdapter(child: SizedBox(height: 14)),
      if (results.isEmpty)
        SliverToBoxAdapter(
          child: _status(context, state, hasItems: state.artworks.isNotEmpty),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              childAspectRatio: 0.7,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => ArtworkCard(
                key: ValueKey(results[index].id),
                artwork: results[index],
                onTap: () => openArtwork(context, results[index]),
              ),
              childCount: results.length,
            ),
          ),
        ),
    ];
  }
}
