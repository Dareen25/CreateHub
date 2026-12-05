import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../discovery/data/discovery_models.dart';
import '../../../discovery/presentation/discovery_style.dart';
import '../../../discovery/presentation/widgets/discovery_widgets.dart' show ChipPill;
import '../cubit/seller_cubit.dart';
import '../seller_routes.dart';
import '../widgets/seller_widgets.dart';

/// Seller panel home: my products and my artworks.
class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});

  @override
  State<SellerDashboardScreen> createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> {
  bool artTab = false;
  ListingStatus? filter;

  @override
  void initState() {
    super.initState();
    final c = context.read<SellerCubit>();
    if (c.state.data!.loaded) c.load(); // refresh when the panel is opened again
  }

  Future<void> _delete(String name, Future<String?> Function() run) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(ctx, 'Delete permanently?', 'حذف نهائي؟')),
        content: Text(name),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr(ctx, 'Cancel', 'إلغاء'))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr(ctx, 'Delete', 'حذف'), style: const TextStyle(color: DC.red))),
        ],
      ),
    );
    if (ok != true) return;
    final err = await run();
    if (mounted && err != null) snack(context, err);
  }

  Future<void> _stock(Product p) async {
    final ctrl = TextEditingController(text: '${p.stock}');
    final v = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(ctx, 'Update stock', 'تحديث الكمية')),
        content: TextField(controller: ctrl, keyboardType: TextInputType.number, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr(ctx, 'Cancel', 'إلغاء'))),
          TextButton(onPressed: () => Navigator.pop(ctx, int.tryParse(ctrl.text.trim())), child: Text(tr(ctx, 'Save', 'حفظ'))),
        ],
      ),
    );
    if (v == null || v < 0 || !mounted) return;
    final err = await context.read<SellerCubit>().updateStock(p, v);
    if (mounted && err != null) snack(context, err);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SellerCubit>();
    final bs = context.watch<SellerCubit>().state;
    final d = bs.data!;
    final dark = isDark(context);

    final prods = d.products.where((p) => filter == null || statusOf(p) == filter).toList();
    final arts = d.artworks.where((a) => filter == null || (filter == ListingStatus.published ? a.isActive : filter == ListingStatus.hidden ? !a.isActive : false)).toList();
    final chips = artTab
        ? <ListingStatus?, String>{null: tr(context, 'All', 'الكل'), ListingStatus.published: tr(context, 'Visible', 'ظاهر'), ListingStatus.hidden: tr(context, 'Hidden', 'مخفي')}
        : <ListingStatus?, String>{
            null: tr(context, 'All', 'الكل'),
            for (final s in ListingStatus.values) s: statusLabel(context, s),
          };
    final count = artTab ? arts.length : prods.length;

    return discoveryThemed(
      context,
      Scaffold(
        backgroundColor: dark ? DC.ink : DC.cream,
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: DC.mint,
          foregroundColor: DC.ink,
          icon: const Icon(Icons.add),
          label: Text(artTab ? tr(context, 'Add artwork', 'إضافة عمل فني') : tr(context, 'Add product', 'إضافة منتج')),
          onPressed: () => context.push(artTab ? SellerRoutes.artwork : SellerRoutes.product),
        ),
        body: Column(children: [
          Container(
            padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 14, 16, 16),
            decoration: BoxDecoration(
              color: DC.section(Section.artists, dark, gallery: artTab),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(
                  backgroundColor: dark ? DC.ink : Colors.white,
                  child: Text(d.name.isEmpty ? '?' : d.name[0].toUpperCase(), style: TextStyle(fontWeight: FontWeight.w800, color: dark ? Colors.white : DC.ink)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tr(context, 'Seller Panel', 'لوحة البائع'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    Text(d.name, style: const TextStyle(fontSize: 12.5)),
                  ]),
                ),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                StatCard(value: d.products.length, label: tr(context, 'Products', 'المنتجات')),
                const SizedBox(width: 8),
                StatCard(value: d.products.where((p) => statusOf(p) == ListingStatus.pending).length, label: tr(context, 'Pending', 'قيد المراجعة')),
                const SizedBox(width: 8),
                StatCard(value: d.products.where((p) => statusOf(p) == ListingStatus.published).length, label: tr(context, 'Published', 'منشور')),
                const SizedBox(width: 8),
                StatCard(value: d.artworks.length, label: tr(context, 'Artworks', 'الأعمال')),
              ]),
              const SizedBox(height: 14),
              SegToggle(
                left: tr(context, 'My Products', 'منتجاتي'),
                right: tr(context, 'My Artworks', 'أعمالي الفنية'),
                rightSelected: artTab,
                onChanged: (v) => setState(() {
                  artTab = v;
                  filter = null;
                }),
              ),
            ]),
          ),
          Expanded(
            child: bs.isLoading == true && !d.loaded
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: cubit.load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                      children: [
                        if (bs.errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(bs.errorMessage!, style: const TextStyle(color: DC.red)),
                          ),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(children: [
                            for (final e in chips.entries) ChipPill(label: e.value, selected: filter == e.key, onTap: () => setState(() => filter = e.key)),
                          ]),
                        ),
                        const SizedBox(height: 14),
                        if (count == 0)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 48),
                            child: Column(children: [
                              Icon(artTab ? Icons.brush_outlined : Icons.inventory_2_outlined, size: 48, color: Colors.grey),
                              const SizedBox(height: 10),
                              Text(artTab ? tr(context, 'No artworks here yet', 'لا توجد أعمال فنية هنا بعد') : tr(context, 'No products here yet', 'لا توجد منتجات هنا بعد')),
                            ]),
                          )
                        else if (artTab)
                          for (final a in arts) _artCard(context, cubit, a, d.categories)
                        else
                          for (final p in prods) _productCard(context, cubit, p),
                      ],
                    ),
                  ),
          ),
        ]),
      ),
    );
  }

  Widget _productCard(BuildContext context, SellerCubit cubit, Product p) {
    final st = statusOf(p);
    final menu = <PopupMenuEntry<String>>[
      PopupMenuItem(value: 'edit', child: Text(tr(context, 'Edit', 'تعديل'))),
      PopupMenuItem(value: 'stock', child: Text(tr(context, 'Update stock', 'تحديث الكمية'))),
      if (st == ListingStatus.published) PopupMenuItem(value: 'hide', child: Text(tr(context, 'Hide from customers', 'إخفاء عن العملاء'))),
      if (st == ListingStatus.hidden) PopupMenuItem(value: 'hide', child: Text(tr(context, 'Show again', 'إظهار مرة أخرى'))),
      PopupMenuItem(value: 'delete', child: Text(tr(context, 'Delete', 'حذف'), style: const TextStyle(color: DC.red))),
    ];
    return ListingCard(
      title: tr(context, p.nameEn, p.nameAr.isEmpty ? p.nameEn : p.nameAr),
      subtitle: '${egp(context, p.price)}  •  ${tr(context, 'Stock', 'الكمية')}: ${p.stock}',
      badge: StatusBadge(label: statusLabel(context, st), color: statusColor(st)),
      imageUrl: p.imageUrl,
      note: st == ListingStatus.rejected
          ? '${tr(context, 'Rejected by admin. Edit it and submit again.', 'تم رفضه من الإدارة. عدّله وأرسله مرة أخرى.')}${p.rejectionReason.isEmpty ? '' : '\n${tr(context, 'Reason', 'السبب')}: ${p.rejectionReason}'}'
          : null,
      menu: menu,
      onTap: () => context.push(SellerRoutes.product, extra: p),
      onSelected: (v) async {
        switch (v) {
          case 'edit':
            context.push(SellerRoutes.product, extra: p);
          case 'stock':
            _stock(p);
          case 'hide':
            final err = await cubit.toggleHidden(p);
            if (mounted && err != null) snack(context, err);
          case 'delete':
            _delete(p.nameEn, () => cubit.deleteProduct(p));
        }
      },
    );
  }

  Widget _artCard(BuildContext context, SellerCubit cubit, Artwork a, List<ProductCategory> cats) {
    final typeCat = cats.where((c) => c.id == a.type);
    final typeName = typeCat.isEmpty ? a.type : tr(context, typeCat.first.nameEn, typeCat.first.nameAr);
    final label = a.isActive ? tr(context, 'Visible in gallery', 'ظاهر في المعرض') : tr(context, 'Hidden', 'مخفي');
    return ListingCard(
      title: tr(context, a.titleEn, a.titleAr.isEmpty ? a.titleEn : a.titleAr),
      subtitle: '${egp(context, a.price)}  •  $typeName',
      badge: StatusBadge(label: label, color: a.isActive ? statusColor(ListingStatus.published) : statusColor(ListingStatus.hidden)),
      imageUrl: a.imageUrl,
      menu: [
        PopupMenuItem(value: 'edit', child: Text(tr(context, 'Edit', 'تعديل'))),
        PopupMenuItem(value: 'hide', child: Text(a.isActive ? tr(context, 'Hide from gallery', 'إخفاء من المعرض') : tr(context, 'Show in gallery', 'إظهار في المعرض'))),
        PopupMenuItem(value: 'delete', child: Text(tr(context, 'Delete', 'حذف'), style: const TextStyle(color: DC.red))),
      ],
      onTap: () => context.push(SellerRoutes.artwork, extra: a),
      onSelected: (v) async {
        switch (v) {
          case 'edit':
            context.push(SellerRoutes.artwork, extra: a);
          case 'hide':
            final err = await cubit.toggleArtworkVisible(a);
            if (mounted && err != null) snack(context, err);
          case 'delete':
            _delete(a.titleEn, () => cubit.deleteArtwork(a));
        }
      },
    );
  }
}
