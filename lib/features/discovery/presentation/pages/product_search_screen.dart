import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/di/di.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/discovery_models.dart';
import '../../domain/discovery_logic.dart';
import '../cubit/discovery_cubit.dart';
import '../cubit/discovery_state.dart';
import '../widgets/catalog_message.dart';
import '../widgets/catalog_quick_view.dart';
import '../widgets/product_card.dart';
import '../widgets/product_filter_sheet.dart';
import '../widgets/sort_labels.dart';

/// What the search screen starts with (passed through `GoRouter.extra`).
class ProductSearchArgs {
  const ProductSearchArgs({
    this.section,
    this.categoryId,
    this.text = '',
    this.autofocus = false,
  });

  final DiscoverySection? section;
  final String? categoryId;
  final String text;
  final bool autofocus;
}

/// Browse a section / subcategory, search by text, filter and sort.
class ProductSearchScreen extends StatefulWidget {
  const ProductSearchScreen({this.args = const ProductSearchArgs(), super.key});

  final ProductSearchArgs args;

  @override
  State<ProductSearchScreen> createState() => _ProductSearchScreenState();
}

class _ProductSearchScreenState extends State<ProductSearchScreen> {
  final DiscoveryCubit _cubit = getIt<DiscoveryCubit>();
  late final TextEditingController _controller;
  late ProductQuery _query;

  @override
  void initState() {
    super.initState();
    _query = ProductQuery(
      text: widget.args.text,
      section: widget.args.section,
      categoryId: widget.args.categoryId,
    );
    _controller = TextEditingController(text: widget.args.text);
    _cubit.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _sectionLabel(AppLocalizations l10n, DiscoverySection section) =>
      switch (section) {
        DiscoverySection.artists => l10n.artists,
        DiscoverySection.diyMakers => l10n.diyMakers,
        DiscoverySection.handmade => l10n.handmade,
      };

  Future<void> _openFilters() async {
    final result = await showProductFilterSheet(context, _query);
    if (result != null && mounted) setState(() => _query = result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _query.section == null
              ? l10n.productsTitle
              : _sectionLabel(l10n, _query.section!),
        ),
      ),
      body: BlocBuilder<DiscoveryCubit, DiscoveryState>(
        bloc: _cubit,
        builder: (context, state) {
          final subcategories = _query.section == null
              ? const []
              : state.tree.subcategoriesOf(_query.section!);
          final results = applyProductQuery(
            state.products,
            state.tree,
            _query,
            languageCode: lang,
          );

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        autofocus: widget.args.autofocus,
                        textInputAction: TextInputAction.search,
                        onChanged: (value) => setState(
                          () => _query = _query.copyWith(text: value),
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.searchHint,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _controller.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: () {
                                    _controller.clear();
                                    setState(
                                      () => _query = _query.copyWith(text: ''),
                                    );
                                  },
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: l10n.filters,
                      onPressed: _openFilters,
                      icon: Badge(
                        isLabelVisible: _query.hasActiveFilters,
                        child: const Icon(Icons.tune_rounded),
                      ),
                    ),
                    PopupMenuButton<ProductSort>(
                      tooltip: l10n.sortBy,
                      icon: const Icon(Icons.sort_rounded),
                      initialValue: _query.sort,
                      onSelected: (sort) =>
                          setState(() => _query = _query.copyWith(sort: sort)),
                      itemBuilder: (_) => [
                        for (final sort in ProductSort.values)
                          PopupMenuItem(
                            value: sort,
                            child: Text(productSortLabel(l10n, sort)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _chip(
                      label: l10n.allLabel,
                      selected: _query.section == null,
                      onTap: () => setState(
                        () => _query = _query.copyWith(
                          clearSection: true,
                          clearCategory: true,
                        ),
                      ),
                    ),
                    for (final section in DiscoverySection.values)
                      _chip(
                        label: _sectionLabel(l10n, section),
                        selected: _query.section == section,
                        onTap: () => setState(
                          () => _query = _query.copyWith(
                            section: section,
                            clearCategory: true,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (subcategories.isNotEmpty)
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _chip(
                        label: '${l10n.subcategories}: ${l10n.allLabel}',
                        selected: _query.categoryId == null,
                        onTap: () => setState(
                          () => _query = _query.copyWith(clearCategory: true),
                        ),
                      ),
                      for (final category in subcategories)
                        _chip(
                          label: category.name.of(lang),
                          selected: _query.categoryId == category.id,
                          onTap: () => setState(
                            () => _query = _query.copyWith(
                              categoryId: category.id,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              Expanded(child: _body(context, state, results)),
            ],
          );
        },
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );

  Widget _body(
    BuildContext context,
    DiscoveryState state,
    List<Product> results,
  ) {
    final l10n = AppLocalizations.of(context)!;

    if (state.isLoading && state.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == DiscoveryStatus.failure && state.products.isEmpty) {
      return CatalogMessage(
        icon: Icons.cloud_off_outlined,
        title: state.errorCode == 'permission-denied'
            ? l10n.discoveryPermissionDenied
            : l10n.discoveryLoadError,
        actionLabel: l10n.retry,
        onAction: () => _cubit.load(force: true),
      );
    }
    if (results.isEmpty) {
      return CatalogMessage(
        icon: Icons.search_off_rounded,
        title: l10n.noResults,
        message: l10n.noResultsHint,
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.itemsCount(results.length),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              childAspectRatio: 0.64,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: results.length,
            itemBuilder: (context, index) {
              final product = results[index];
              return ProductCard(
                key: ValueKey(product.id),
                product: product,
                onTap: () => openProduct(context, product),
              );
            },
          ),
        ),
      ],
    );
  }
}
