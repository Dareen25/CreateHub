import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:createhub/core/router/route_path.dart';
import 'package:go_router/go_router.dart';
import '../cubit/discovery_cubit.dart';
import '../discovery_routes.dart';
import '../widgets/filter_sheet.dart';
import '../../data/discovery_models.dart';
import '../discovery_style.dart';
import '../widgets/discovery_widgets.dart';

/// One of the three sections: Artists & Art Supplies (+ Artists' Gallery tab), DIY & Makers, Handmade & Gifts.
class SectionScreen extends StatefulWidget {
  const SectionScreen({super.key, required this.section, this.startOnGallery = false});
  final Section section;
  final bool startOnGallery;
  @override
  State<SectionScreen> createState() => _SectionScreenState();
}

class _SectionScreenState extends State<SectionScreen> {
  late bool gallery = widget.startOnGallery;
  ProductFilter filter = ProductFilter();
  String? galleryType; // null = All

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DiscoveryCubit>();
    final bs = context.watch<DiscoveryCubit>().state;
    final c = bs.data!;
    final dark = isDark(context);
    final s = widget.section;
    final cats = c.categoriesOf(s);
    final products = c.browse(s, filter);
    final isArtists = s == Section.artists;

    final titles = {
      Section.artists: (gallery ? tr(context, "Artists' Gallery", 'معرض الفنانين') : tr(context, 'Artists & Art Supplies', 'الفنانون وأدوات الرسم')),
      Section.diy: tr(context, 'DIY & Makers', 'اصنعها بنفسك'),
      Section.handmade: tr(context, 'Handmade & Gifts', 'هاند ميد وهدايا'),
    };
    final subs = {
      Section.artists: gallery
          ? tr(context, 'Discover and support amazing artists', 'اكتشف الفنانين وادعمهم')
          : tr(context, 'Studio-grade pigments, brushes, and original Egyptian artworks.', 'ألوان وفرش احترافية وأعمال فنية مصرية أصلية.'),
      Section.diy: tr(context, 'Tools, materials and kits for your ideas', 'أدوات وخامات وحقائب لأفكارك'),
      Section.handmade: tr(context, 'Unique pieces for you and your loved ones', 'قطع مميزة لك ولأحبائك'),
    };
    final browseTitle = {
      Section.artists: tr(context, 'Browse Supplies', 'تصفح المستلزمات'),
      Section.diy: tr(context, 'Shop by Category', 'تسوق حسب القسم'),
      Section.handmade: tr(context, 'Explore Gifts', 'استكشف الهدايا'),
    };
    final listTitle = {
      Section.artists: tr(context, 'Popular Supplies', 'الأكثر طلباً'),
      Section.diy: tr(context, 'Featured Kits & Tools', 'حقائب وأدوات مميزة'),
      Section.handmade: tr(context, 'Curated Handmade', 'هاند ميد مختار'),
    };
    final hint = gallery
        ? tr(context, 'Search artworks, artists...', 'ابحث عن أعمال، فنانين...')
        : {
            Section.artists: tr(context, 'Search art supplies, brushes, paints...', 'ابحث عن أدوات رسم، فرش، ألوان...'),
            Section.diy: tr(context, 'Search tools, DIY kits, wood...', 'ابحث عن أدوات، حقائب، خشب...'),
            Section.handmade: tr(context, 'Search handmade gifts, ceramics...', 'ابحث عن هدايا هاند ميد، سيراميك...'),
          }[s]!;

    final artworks = c.galleryOf(galleryType);

    return discoveryThemed(context, Scaffold(
      backgroundColor: dark ? DC.ink : DC.cream,
      bottomNavigationBar: SectionNavBar(
        current: s,
        onTap: (t) {
          if (t != s) context.pushReplacement(DiscoveryRoutes.section(t));
        },
      ),
      body: Column(children: [
        Container(
          padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 8, 16, 16),
          decoration: BoxDecoration(
            color: DC.section(s, dark, gallery: gallery),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              GestureDetector(
                onTap: () => context.canPop() ? context.pop() : context.go(RoutePath.homeRoute),
                child: CircleAvatar(
                  backgroundColor: dark ? DC.ink : Colors.white,
                  child: Icon(Directionality.of(context) == TextDirection.rtl ? Icons.arrow_forward : Icons.arrow_back, size: 20, color: dark ? Colors.white : DC.ink),
                ),
              ),
              const CartButton(),
            ]),
            const SizedBox(height: 12),
            FakeSearchBar(
              hint: hint,
              onTap: () => context.push(DiscoveryRoutes.search(s)),
            ),
            const SizedBox(height: 14),
            Text(titles[s]!, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(subs[s]!, style: const TextStyle(fontSize: 12.5)),
            if (isArtists) ...[
              const SizedBox(height: 14),
              _Toggle(
                left: tr(context, 'Art Supplies', 'مستلزمات الفن'),
                right: tr(context, "Artists' Gallery", 'معرض الفنانين'),
                rightSelected: gallery,
                onChanged: (v) => setState(() => gallery = v),
              ),
            ],
          ]),
        ),
        Expanded(
          child: bs.isLoading == true
              ? const Center(child: CircularProgressIndicator())
              : bs.errorMessage != null
                  ? DiscoveryErrorView(message: bs.errorMessage ?? '', onRetry: cubit.init)
                  : gallery
                      ? _galleryBody(context, artworks, c.galleryTypes)
                      : CustomScrollView(
                          slivers: [
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                              sliver: SliverToBoxAdapter(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(browseTitle[s]!, style: const TextStyle(fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 12),
                                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                    for (final cat in cats)
                                      CategoryIcon(
                                        icon: cat.icon,
                                        label: tr(context, cat.nameEn, cat.nameAr),
                                        selected: filter.categoryId == cat.id,
                                        onTap: () => setState(() => filter.categoryId = filter.categoryId == cat.id ? null : cat.id),
                                      ),
                                    CategoryIcon(
                                      icon: Icons.apps,
                                      label: tr(context, 'More', 'المزيد'),
                                      onTap: () async {
                                        final f = await showFilterSheet(context, filter, cats);
                                        if (f != null) setState(() => filter = f);
                                      },
                                    ),
                                  ]),
                                  const SizedBox(height: 20),
                                  Row(children: [
                                    Expanded(child: Text(listTitle[s]!, style: const TextStyle(fontWeight: FontWeight.w800))),
                                    Text('${products.length} ${tr(context, 'items', 'منتج')}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                    IconButton(
                                      icon: Badge(isLabelVisible: filter.isActive, smallSize: 8, child: const Icon(Icons.tune, size: 20)),
                                      onPressed: () async {
                                        final f = await showFilterSheet(context, filter, cats);
                                        if (f != null) setState(() => filter = f);
                                      },
                                    ),
                                  ]),
                                ]),
                              ),
                            ),
                            if (products.isEmpty)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Center(child: Text(tr(context, 'No products match these filters.', 'لا توجد منتجات مطابقة للفلاتر.'))),
                                ),
                              )
                            else
                              SliverPadding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), sliver: productGrid(context, products, s)),
                          ],
                        ),
        ),
      ]),
    ));
  }

  Widget _galleryBody(BuildContext context, List<Artwork> art, List<ProductCategory> galleryTypes) {
    final types = <String?, String>{
      null: tr(context, 'All', 'الكل'),
      for (final t in galleryTypes) t.id: tr(context, t.nameEn, t.nameAr),
    };
    return CustomScrollView(slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        sliver: SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final e in types.entries) ChipPill(label: e.value, selected: galleryType == e.key, onTap: () => setState(() => galleryType = e.key)),
            ]),
          ),
        ),
      ),
      if (art.isEmpty)
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(tr(context, 'No artworks of this type yet.', 'لا توجد أعمال من هذا النوع بعد.')))))
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.7),
            delegate: SliverChildBuilderDelegate((_, i) => ArtworkCard(art: art[i]), childCount: art.length),
          ),
        ),
    ]);
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.left, required this.right, required this.rightSelected, required this.onChanged});
  final String left, right;
  final bool rightSelected;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    Widget seg(String t, bool sel, bool value) => Expanded(
          child: GestureDetector(
            onTap: () => onChanged(value),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: sel ? (dark ? DC.mint : DC.ink) : null, borderRadius: BorderRadius.circular(20)),
              child: Text(t, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? (dark ? DC.ink : Colors.white) : null)),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: dark ? DC.ink : Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Row(children: [seg(left, !rightSelected, false), seg(right, rightSelected, true)]),
    );
  }
}
