import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../cubit/discovery_cubit.dart';
import '../discovery_routes.dart';
import '../../data/discovery_models.dart';
import '../discovery_style.dart';
import '../widgets/discovery_widgets.dart';
import '../widgets/role_entry_banner.dart';

/// Put this inside the team's HomeScreen. It brings its own cubit and fonts.
class DiscoveryHomeView extends StatelessWidget {
  const DiscoveryHomeView({super.key});
  @override
  Widget build(BuildContext context) => const DiscoveryScope(child: _HomeBody());
}

class _HomeBody extends StatefulWidget {
  const _HomeBody();
  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  String? chip; // category id for Featured filter

  void _open(Section s) => context.push(DiscoveryRoutes.section(s));

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DiscoveryCubit>();
    final bs = context.watch<DiscoveryCubit>().state;
    final c = bs.data!;
    final dark = isDark(context);
    final featured = c.featured(categoryId: chip);
    final chips = <String?, String>{
      null: tr(context, 'All', 'الكل'),
      for (final cat in c.categories.where((x) => !x.isMain && !x.isGalleryType).take(5)) cat.id: tr(context, cat.nameEn, cat.nameAr),
    };

    Widget bigCard(Section s, String title, String sub, IconData icon, {bool wide = false}) => GestureDetector(
          onTap: () => _open(s),
          child: Container(
            height: wide ? 70 : 110,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: DC.section(s, dark), borderRadius: BorderRadius.circular(18)),
            child: wide
                ? Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                      Text(sub, style: const TextStyle(fontSize: 10)),
                    ])),
                    CircleAvatar(backgroundColor: dark ? DC.ink : Colors.white, child: Icon(icon, size: 18, color: dark ? Colors.white : DC.ink)),
                  ])
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CircleAvatar(radius: 16, backgroundColor: dark ? DC.ink : Colors.white, child: Icon(icon, size: 16, color: dark ? Colors.white : DC.ink)),
                    const Spacer(),
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                    Text(sub, style: const TextStyle(fontSize: 10)),
                  ]),
          ),
        );

    return discoveryThemed(context, Scaffold(
      backgroundColor: dark ? DC.ink : DC.cream,
      body: SafeArea(
        child: bs.isLoading == true
            ? const Center(child: CircularProgressIndicator())
            : bs.errorMessage != null
                ? DiscoveryErrorView(message: bs.errorMessage ?? '', onRetry: cubit.init)
                : CustomScrollView(slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          Row(children: [
                            const CircleAvatar(radius: 16, backgroundColor: DC.mint, child: Icon(Icons.palette, size: 18, color: DC.ink)),
                            const SizedBox(width: 8),
                            const Text('CreateHub', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            const Spacer(),
                            _icon(context, Icons.favorite_border, DiscoveryHooks.onFavoritesTap),
                            _icon(context, Icons.auto_awesome, DiscoveryHooks.onChatbotTap),
                            _icon(context, Icons.notifications_none, DiscoveryHooks.onNotificationsTap),
                            const CartButton(),
                          ]),
                          const SizedBox(height: 14),
                          FakeSearchBar(
                            hint: tr(context, 'Search for products, artists, tools...', 'ابحث عن منتجات، فنانين، أدوات...'),
                            onTap: () => context.push(DiscoveryRoutes.search()),
                          ),
                          const SizedBox(height: 14),
                          const RoleEntryBanner(),
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(color: dark ? DC.darkCard : const Color(0xFFEFEBE4), borderRadius: BorderRadius.circular(20)),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(tr(context, 'Good tools,\nBrighter ideas', 'أدوات أفضل،\nأفكار أكثر إشراقاً'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.2)),
                              const SizedBox(height: 6),
                              Text(tr(context, 'Curated supplies & local art across Egypt.', 'خامات مختارة وأعمال فنية محلية في مصر.'), style: const TextStyle(fontSize: 12)),
                              const SizedBox(height: 12),
                              FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: dark ? DC.mint : DC.ink, foregroundColor: dark ? DC.ink : Colors.white),
                                onPressed: () => _open(Section.artists),
                                child: Text(tr(context, 'Shop Now', 'تسوق الآن')),
                              ),
                            ]),
                          ),
                          const SizedBox(height: 20),
                          Text(tr(context, 'Categories', 'الأقسام'), style: const TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 10),
                          bigCard(Section.artists, tr(context, 'Artists & Art Supplies', 'الفنانون وأدوات الرسم'), tr(context, 'Paints, Canvases & Local Gallery', 'ألوان وكانفاس ومعرض محلي'), Icons.brush, wide: true),
                          const SizedBox(height: 10),
                          Row(children: [
                            Expanded(child: bigCard(Section.diy, tr(context, 'DIY & Makers', 'اصنعها بنفسك'), tr(context, 'Tools & Kits', 'أدوات وحقائب'), Icons.hardware)),
                            const SizedBox(width: 10),
                            Expanded(child: bigCard(Section.handmade, tr(context, 'Handmade & Gifts', 'هاند ميد وهدايا'), tr(context, 'Custom Pieces', 'قطع مخصصة'), Icons.redeem)),
                          ]),
                          const SizedBox(height: 14),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(children: [
                              for (final e in chips.entries) ChipPill(label: e.value, selected: chip == e.key, onTap: () => setState(() => chip = e.key)),
                            ]),
                          ),
                          const SizedBox(height: 18),
                          Text(tr(context, 'Featured Creations', 'إبداعات مختارة'), style: const TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 10),
                        ]),
                      ),
                    ),
                    if (featured.isEmpty)
                      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(tr(context, 'Nothing here yet.', 'لا يوجد شيء هنا بعد.')))))
                    else
                      SliverPadding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), sliver: productGrid(context, featured, null)),
                  ]),
      ),
    ));
  }

  Widget _icon(BuildContext context, IconData i, void Function(BuildContext)? onTap) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: GestureDetector(onTap: onTap == null ? null : () => onTap(context), child: Icon(i, size: 22)),
      );
}
