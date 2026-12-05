import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/discovery_cubit.dart';
import '../widgets/filter_sheet.dart';
import '../../data/discovery_models.dart';
import '../discovery_style.dart';
import '../widgets/discovery_widgets.dart';

/// Search over products. Pass [section] to search inside one section only.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.section});
  final Section? section;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final text = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<DiscoveryCubit>().clear());
  }

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  void _go() => context.read<DiscoveryCubit>().search(text.text, section: widget.section);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DiscoveryCubit>();
    final c = context.watch<DiscoveryCubit>().state.data!;
    final cats = c.filterCategories(widget.section);
    return discoveryThemed(context, Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: text,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _go(),
          decoration: InputDecoration(
            hintText: tr(context, 'Search for products, artists, tools...', 'ابحث عن منتجات، فنانين، أدوات...'),
            border: InputBorder.none,
            suffixIcon: c.searchStatus == SearchStatus.idle
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      text.clear();
                      cubit.clear();
                    },
                  ),
          ),
        ),
        actions: [
          IconButton(
            icon: Badge(isLabelVisible: c.filter.isActive, smallSize: 8, child: const Icon(Icons.tune)),
            onPressed: () async {
              final f = await showFilterSheet(context, c.filter, cats);
              if (f != null) cubit.setFilter(f);
            },
          ),
        ],
      ),
      body: switch (c.searchStatus) {
        SearchStatus.idle => _Message(icon: Icons.search, text: tr(context, 'Search by product, artist or seller name', 'ابحث باسم المنتج أو الفنان أو البائع')),
        SearchStatus.loading => const Center(child: CircularProgressIndicator()),
        SearchStatus.noResults => _Message(
            icon: Icons.search_off,
            text: tr(context, 'No products match "${c.query}". Try another word or reset the filters.', 'لا توجد منتجات مطابقة لـ "${c.query}". جرّب كلمة أخرى أو أعد ضبط الفلاتر.')),
        SearchStatus.error => _Message(
            icon: Icons.wifi_off,
            text: tr(context, 'Search failed. Check your connection.', 'فشل البحث. تأكد من الاتصال.'),
            action: FilledButton(onPressed: cubit.retry, child: Text(tr(context, 'Retry', 'إعادة المحاولة')))),
        SearchStatus.results => CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Text('${c.results.length} ${tr(context, 'items', 'منتج')}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: productGrid(context, c.results, widget.section),
              ),
            ],
          ),
      },
    ));
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});
  final IconData icon;
  final String text;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ]),
        ),
      );
}
