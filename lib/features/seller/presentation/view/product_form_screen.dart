import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../discovery/data/discovery_models.dart';
import '../../../discovery/presentation/discovery_style.dart';
import '../../../discovery/presentation/widgets/discovery_widgets.dart' show ChipPill;
import '../../data/seller_config.dart';
import '../cubit/seller_cubit.dart';
import '../../data/seller_repository.dart';
import '../widgets/seller_widgets.dart';

/// Add or edit a product. [product] == null means "add".
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});
  final Product? product;
  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _nameEn, _nameAr, _desc, _price, _stock, _discount;
  late Section _section;
  String? _categoryId;
  late List<String> _urls;
  final List<PickedImage> _picked = [];
  bool _busy = false;

  Product? get _p => widget.product;
  String get _status => _p?.approvalStatus ?? ProductStatus.draft;

  @override
  void initState() {
    super.initState();
    final p = _p;
    _nameEn = TextEditingController(text: p?.nameEn ?? '');
    _nameAr = TextEditingController(text: p?.nameAr ?? '');
    _desc = TextEditingController(text: p?.description ?? '');
    _price = TextEditingController(text: p == null ? '' : '${p.price}');
    _stock = TextEditingController(text: p == null ? '' : '${p.stock}');
    _discount = TextEditingController(text: p == null || p.discountPercent == 0 ? '' : '${p.discountPercent}');
    _section = p?.section ?? Section.artists;
    _categoryId = p?.categoryId.isEmpty == true ? null : p?.categoryId;
    _urls = [...?p?.imageUrls];
  }

  @override
  void dispose() {
    for (final c in [_nameEn, _nameAr, _desc, _price, _stock, _discount]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImages() async {
    final room = SellerConfig.maxProductImages - _urls.length - _picked.length;
    if (room <= 0) return;
    final files = await ImagePicker().pickMultiImage(maxWidth: 700, maxHeight: 700, imageQuality: 60);
    var tooBig = false;
    for (final f in files.take(room)) {
      final b = await f.readAsBytes();
      if (b.length > SellerConfig.maxImageBytes) {
        tooBig = true;
        continue;
      }
      _picked.add(PickedImage(b, f.name));
    }
    if (mounted && tooBig) snack(context, tr(context, 'Image is too large. Choose a smaller one (JPG works best).', 'الصورة كبيرة جداً. اختر صورة أصغر (يفضل JPG).'));
    if (mounted) setState(() {});
  }

  Future<void> _save({required bool submit}) async {
    if (!_key.currentState!.validate()) return;
    if (_categoryId == null) return snack(context, tr(context, 'Choose a category', 'اختر القسم الفرعي'));
    if (submit && _urls.isEmpty && _picked.isEmpty) return snack(context, tr(context, 'Add at least one image', 'أضف صورة واحدة على الأقل'));

    final cubit = context.read<SellerCubit>();
    final me = cubit.me;
    if (me == null) return snack(context, tr(context, 'Not signed in as seller', 'لم يتم تسجيل الدخول كبائع'));

    final base = _p ??
        Product(id: '', sellerId: me.uid, sellerName: me.name, categoryId: '', section: _section, nameEn: '', nameAr: '', price: 0, stock: 0, approvalStatus: ProductStatus.draft, isActive: true);
    final draft = base.copyWith(
      sellerName: me.name,
      section: _section,
      categoryId: _categoryId,
      nameEn: _nameEn.text.trim(),
      nameAr: _nameAr.text.trim(),
      description: _desc.text.trim(),
      price: double.parse(_price.text.trim().replaceAll(',', '.')),
      stock: int.parse(_stock.text.trim()),
      discountPercent: int.tryParse(_discount.text.trim()) ?? 0,
      imageUrls: _urls,
    );

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final err = await cubit.saveProduct(draft, submit: submit, newImages: _picked);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) return snack(context, err);
    messenger.showSnackBar(SnackBar(
      content: Text(submit || _status == ProductStatus.published || _status == ProductStatus.pending
          ? tr(context, 'Sent for admin approval', 'تم الإرسال لمراجعة الإدارة')
          : tr(context, 'Saved as draft', 'تم الحفظ كمسودة')),
    ));
    context.pop();
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? tr(context, 'Required', 'مطلوب') : null;
  String? _number(String? v, {bool integer = false}) {
    if (v == null || v.trim().isEmpty) return tr(context, 'Required', 'مطلوب');
    final n = integer ? int.tryParse(v.trim()) : double.tryParse(v.trim().replaceAll(',', '.'));
    if (n == null || n < 0) return tr(context, 'Enter a valid number', 'أدخل رقماً صحيحاً');
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final cats = context.watch<SellerCubit>().state.data!.categories.where((c) => !c.isMain && !c.isGalleryType && c.section == _section).toList();
    final editingLive = _status == ProductStatus.published || _status == ProductStatus.pending;
    final sections = {
      Section.artists: tr(context, 'Artists & Art', 'الفنانون والفن'),
      Section.diy: tr(context, 'DIY & Makers', 'اصنعها بنفسك'),
      Section.handmade: tr(context, 'Handmade & Gifts', 'هاند ميد وهدايا'),
    };

    return discoveryThemed(
      context,
      Scaffold(
        backgroundColor: dark ? DC.ink : DC.cream,
        appBar: AppBar(
          backgroundColor: DC.section(_section, dark),
          title: Text(_p == null ? tr(context, 'Add product', 'إضافة منتج') : tr(context, 'Edit product', 'تعديل المنتج'), style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: Form(
          key: _key,
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
            if (_status == ProductStatus.rejected)
              _banner(tr(context, 'The admin rejected this product. Fix it and submit again.', 'رفضت الإدارة هذا المنتج. عدّله وأرسله مرة أخرى.'), DC.red),
            if (editingLive)
              _banner(tr(context, 'Changes will be sent to the admin for approval again.', 'سيتم إرسال التعديلات للإدارة للموافقة مرة أخرى.'), const Color(0xFFD99A1E)),
            sectionLabel(tr(context, 'Images (up to ${SellerConfig.maxProductImages})', 'الصور (حتى ${SellerConfig.maxProductImages})')),
            ImageStrip(
              urls: _urls,
              picked: _picked,
              max: SellerConfig.maxProductImages,
              onAdd: _pickImages,
              onRemoveUrl: (i) => setState(() => _urls.removeAt(i)),
              onRemovePicked: (i) => setState(() => _picked.removeAt(i)),
            ),
            sectionLabel(tr(context, 'Section', 'القسم')),
            Wrap(runSpacing: 8, children: [
              for (final e in sections.entries)
                ChipPill(
                  label: e.value,
                  selected: _section == e.key,
                  onTap: () => setState(() {
                    _section = e.key;
                    _categoryId = null;
                  }),
                ),
            ]),
            sectionLabel(tr(context, 'Category', 'القسم الفرعي')),
            Wrap(runSpacing: 8, children: [
              for (final c in cats) ChipPill(label: tr(context, c.nameEn, c.nameAr), selected: _categoryId == c.id, onTap: () => setState(() => _categoryId = c.id)),
            ]),
            sectionLabel(tr(context, 'Details', 'التفاصيل')),
            TextFormField(controller: _nameEn, decoration: fieldDecoration(context, tr(context, 'Name (English)', 'الاسم (إنجليزي)')), validator: _required),
            const SizedBox(height: 12),
            TextFormField(controller: _nameAr, textDirection: TextDirection.rtl, decoration: fieldDecoration(context, tr(context, 'Name (Arabic)', 'الاسم (عربي)')), validator: _required),
            const SizedBox(height: 12),
            TextFormField(controller: _desc, maxLines: 4, decoration: fieldDecoration(context, tr(context, 'Description', 'الوصف')), validator: _required),
            sectionLabel(tr(context, 'Price & stock', 'السعر والكمية')),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: TextFormField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: fieldDecoration(context, tr(context, 'Price', 'السعر'), suffix: 'EGP'),
                  validator: _number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _stock,
                  keyboardType: TextInputType.number,
                  decoration: fieldDecoration(context, tr(context, 'Stock', 'الكمية')),
                  validator: (v) => _number(v, integer: true),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            TextFormField(
              controller: _discount,
              keyboardType: TextInputType.number,
              decoration: fieldDecoration(context, tr(context, 'Discount (optional)', 'خصم (اختياري)'), suffix: '%'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final n = int.tryParse(v.trim());
                return (n == null || n < 0 || n > 90) ? tr(context, '0 - 90', '٠ - ٩٠') : null;
              },
            ),
            const SizedBox(height: 24),
            if (_busy)
              const Center(child: CircularProgressIndicator())
            else if (editingLive)
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: dark ? DC.mint : DC.ink, foregroundColor: dark ? DC.ink : Colors.white, minimumSize: const Size.fromHeight(50)),
                onPressed: () => _save(submit: true),
                child: Text(tr(context, 'Save & send for approval', 'حفظ وإرسال للمراجعة')),
              )
            else
              Row(children: [
                Expanded(child: OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)), onPressed: () => _save(submit: false), child: Text(tr(context, 'Save draft', 'حفظ كمسودة')))),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: dark ? DC.mint : DC.ink, foregroundColor: dark ? DC.ink : Colors.white, minimumSize: const Size.fromHeight(50)),
                    onPressed: () => _save(submit: true),
                    child: Text(tr(context, 'Submit for approval', 'إرسال للمراجعة')),
                  ),
                ),
              ]),
          ]),
        ),
      ),
    );
  }

  Widget _banner(String text, Color color) => Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
        child: Text(text, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
      );
}
