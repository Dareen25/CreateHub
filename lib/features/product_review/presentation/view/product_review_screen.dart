import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../discovery/data/discovery_models.dart';
import '../../../discovery/presentation/discovery_style.dart';
import '../../../seller/presentation/cubit/seller_cubit.dart' show ListingStatus;
import '../../../seller/presentation/widgets/seller_widgets.dart';
import '../cubit/product_review_cubit.dart';

/// Admin panel: products waiting for approval.
class ProductReviewScreen extends StatelessWidget {
  const ProductReviewScreen({super.key});

  Future<void> _approve(BuildContext context, Product p) async {
    final err = await context.read<ProductReviewCubit>().approve(p);
    if (!context.mounted) return;
    snack(context, err ?? tr(context, 'Approved: now visible to customers', 'تمت الموافقة: المنتج ظاهر للعملاء'));
  }

  Future<void> _reject(BuildContext context, Product p) async {
    final ctrl = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(ctx, 'Reject product', 'رفض المنتج')),
        content: TextField(controller: ctrl, maxLines: 3, decoration: InputDecoration(hintText: tr(ctx, 'Reason (optional)', 'السبب (اختياري)'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr(ctx, 'Cancel', 'إلغاء'))),
          TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: Text(tr(ctx, 'Reject', 'رفض'), style: const TextStyle(color: DC.red))),
        ],
      ),
    );
    if (reason == null || !context.mounted) return;
    final err = await context.read<ProductReviewCubit>().reject(p, reason);
    if (!context.mounted) return;
    snack(context, err ?? tr(context, 'Rejected', 'تم الرفض'));
  }

  void _details(BuildContext context, Product p, List<ProductCategory> cats) {
    final cubitContext = context;
    final cat = cats.where((c) => c.id == p.categoryId);
    final catName = cat.isEmpty ? p.categoryId : tr(context, cat.first.nameEn, cat.first.nameAr);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (p.imageUrls.isNotEmpty)
              SizedBox(
                height: 150,
                child: ListView(scrollDirection: Axis.horizontal, children: [
                  for (final u in p.imageUrls)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 10),
                      child: ClipRRect(borderRadius: BorderRadius.circular(14), child: Image(image: imageProviderFor(u), width: 150, height: 150, fit: BoxFit.cover)),
                    ),
                ]),
              ),
            const SizedBox(height: 14),
            Text(p.nameEn, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            if (p.nameAr.isNotEmpty) Text(p.nameAr, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 10),
            Text('${egp(ctx, p.price)}  •  ${tr(ctx, 'Stock', 'الكمية')}: ${p.stock}  •  $catName'),
            Text('${tr(ctx, 'Seller', 'البائع')}: ${p.sellerName}'),
            if (p.discountPercent > 0) Text('${tr(ctx, 'Discount', 'الخصم')}: ${p.discountPercent}%'),
            const SizedBox(height: 10),
            Text(p.description.isEmpty ? '-' : p.description),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: DC.red, minimumSize: const Size.fromHeight(48)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _reject(cubitContext, p);
                  },
                  child: Text(tr(ctx, 'Reject', 'رفض')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _approve(cubitContext, p);
                  },
                  child: Text(tr(ctx, 'Approve', 'موافقة')),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductReviewCubit>();
    final bs = context.watch<ProductReviewCubit>().state;
    final d = bs.data!;
    final dark = isDark(context);

    return discoveryThemed(
      context,
      Scaffold(
        backgroundColor: dark ? DC.ink : DC.cream,
        body: Column(children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 14, 16, 18),
            decoration: BoxDecoration(
              color: DC.section(Section.artists, dark),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Row(children: [
              GestureDetector(
                onTap: () => context.canPop() ? context.pop() : context.go('/'),
                child: CircleAvatar(
                  backgroundColor: dark ? DC.ink : Colors.white,
                  child: Icon(Directionality.of(context) == TextDirection.rtl ? Icons.arrow_forward : Icons.arrow_back, size: 20, color: dark ? Colors.white : DC.ink),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr(context, 'Review products', 'مراجعة المنتجات'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  Text('${d.products.length} ${tr(context, 'waiting for approval', 'في انتظار الموافقة')}', style: const TextStyle(fontSize: 12.5)),
                ]),
              ),
              IconButton(onPressed: cubit.load, icon: const Icon(Icons.refresh)),
            ]),
          ),
          Expanded(
            child: bs.isLoading == true && !d.loaded
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: cubit.load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                      children: [
                        if (bs.errorMessage != null)
                          Padding(padding: const EdgeInsets.only(bottom: 12), child: SelectableText(bs.errorMessage!, style: const TextStyle(color: DC.red))),
                        if (d.products.isEmpty && bs.errorMessage == null)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 56),
                            child: Column(children: [
                              const Icon(Icons.task_alt, size: 48, color: Colors.grey),
                              const SizedBox(height: 10),
                              Text(tr(context, 'Nothing to review', 'لا يوجد ما يحتاج مراجعة')),
                            ]),
                          ),
                        for (final p in d.products)
                          ListingCard(
                            title: tr(context, p.nameEn, p.nameAr.isEmpty ? p.nameEn : p.nameAr),
                            subtitle: '${p.sellerName}  •  ${egp(context, p.price)}',
                            badge: StatusBadge(label: statusLabel(context, ListingStatus.pending), color: statusColor(ListingStatus.pending)),
                            imageUrl: p.imageUrl,
                            menu: [
                              PopupMenuItem(value: 'details', child: Text(tr(context, 'View details', 'عرض التفاصيل'))),
                              PopupMenuItem(value: 'approve', child: Text(tr(context, 'Approve', 'موافقة'))),
                              PopupMenuItem(value: 'reject', child: Text(tr(context, 'Reject', 'رفض'), style: const TextStyle(color: DC.red))),
                            ],
                            onTap: () => _details(context, p, d.categories),
                            onSelected: (v) {
                              switch (v) {
                                case 'details':
                                  _details(context, p, d.categories);
                                case 'approve':
                                  _approve(context, p);
                                case 'reject':
                                  _reject(context, p);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
          ),
        ]),
      ),
    );
  }
}
