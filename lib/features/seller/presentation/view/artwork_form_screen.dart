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

/// Add or edit an artwork for the Artists' Gallery. [artwork] == null means "add".
class ArtworkFormScreen extends StatefulWidget {
  const ArtworkFormScreen({super.key, this.artwork});
  final Artwork? artwork;
  @override
  State<ArtworkFormScreen> createState() => _ArtworkFormScreenState();
}

class _ArtworkFormScreenState extends State<ArtworkFormScreen> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _titleEn, _titleAr, _desc, _size, _price;
  late String _type;
  late bool _visible;
  late List<String> _urls;
  final List<PickedImage> _picked = [];
  bool _busy = false;

  Artwork? get _a => widget.artwork;

  @override
  void initState() {
    super.initState();
    final a = _a;
    _titleEn = TextEditingController(text: a?.titleEn ?? '');
    _titleAr = TextEditingController(text: a?.titleAr ?? '');
    _desc = TextEditingController(text: a?.description ?? '');
    _size = TextEditingController(text: a?.size ?? '');
    _price = TextEditingController(text: a == null ? '' : '${a.price}');
    final galleryTypes = context.read<SellerCubit>().state.data!.categories.where((c) => !c.isMain && c.isGalleryType).toList();
    _type = a?.type ?? (galleryTypes.isEmpty ? 'paintings' : galleryTypes.first.id);
    _visible = a?.isActive ?? true;
    _urls = [...?a?.imageUrls];
  }

  @override
  void dispose() {
    for (final c in [_titleEn, _titleAr, _desc, _size, _price]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImages() async {
    final room = SellerConfig.maxArtworkImages - _urls.length - _picked.length;
    if (room <= 0) return;
    final files = await ImagePicker().pickMultiImage(maxWidth: 800, maxHeight: 800, imageQuality: 60);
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

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    if (_urls.isEmpty && _picked.isEmpty) return snack(context, tr(context, 'Add at least one image', 'أضف صورة واحدة على الأقل'));
    final cubit = context.read<SellerCubit>();
    final me = cubit.me;
    if (me == null) return snack(context, tr(context, 'Not signed in as seller', 'لم يتم تسجيل الدخول كبائع'));

    final base = _a ?? Artwork(id: '', titleEn: '', titleAr: '', artistId: me.uid, artistName: me.name, type: _type, price: 0);
    final draft = base.copyWith(
      artistName: me.name,
      titleEn: _titleEn.text.trim(),
      titleAr: _titleAr.text.trim(),
      description: _desc.text.trim(),
      size: _size.text.trim(),
      type: _type,
      price: double.parse(_price.text.trim().replaceAll(',', '.')),
      isActive: _visible,
      imageUrls: _urls,
    );
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final err = await cubit.saveArtwork(draft, newImages: _picked);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) return snack(context, err);
    messenger.showSnackBar(SnackBar(content: Text(tr(context, 'Artwork saved', 'تم حفظ العمل الفني'))));
    context.pop();
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? tr(context, 'Required', 'مطلوب') : null;

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final types = <String, String>{
      for (final t in context.watch<SellerCubit>().state.data!.categories.where((c) => !c.isMain && c.isGalleryType)) t.id: tr(context, t.nameEn, t.nameAr),
    };
    return discoveryThemed(
      context,
      Scaffold(
        backgroundColor: dark ? DC.ink : DC.cream,
        appBar: AppBar(
          backgroundColor: DC.section(Section.artists, dark, gallery: true),
          title: Text(_a == null ? tr(context, 'Add artwork', 'إضافة عمل فني') : tr(context, 'Edit artwork', 'تعديل العمل الفني'), style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: Form(
          key: _key,
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
            sectionLabel(tr(context, 'Images (up to ${SellerConfig.maxArtworkImages})', 'الصور (حتى ${SellerConfig.maxArtworkImages})')),
            ImageStrip(
              urls: _urls,
              picked: _picked,
              max: SellerConfig.maxArtworkImages,
              onAdd: _pickImages,
              onRemoveUrl: (i) => setState(() => _urls.removeAt(i)),
              onRemovePicked: (i) => setState(() => _picked.removeAt(i)),
            ),
            sectionLabel(tr(context, 'Type', 'النوع')),
            Wrap(runSpacing: 8, children: [
              for (final e in types.entries) ChipPill(label: e.value, selected: _type == e.key, onTap: () => setState(() => _type = e.key)),
            ]),
            sectionLabel(tr(context, 'Details', 'التفاصيل')),
            TextFormField(controller: _titleEn, decoration: fieldDecoration(context, tr(context, 'Title (English)', 'العنوان (إنجليزي)')), validator: _required),
            const SizedBox(height: 12),
            TextFormField(controller: _titleAr, textDirection: TextDirection.rtl, decoration: fieldDecoration(context, tr(context, 'Title (Arabic)', 'العنوان (عربي)')), validator: _required),
            const SizedBox(height: 12),
            TextFormField(controller: _desc, maxLines: 4, decoration: fieldDecoration(context, tr(context, 'Description', 'الوصف'))),
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: TextFormField(controller: _size, decoration: fieldDecoration(context, tr(context, 'Size', 'المقاس'), hint: '60x80 cm'))),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: fieldDecoration(context, tr(context, 'Price', 'السعر'), suffix: 'EGP'),
                  validator: (v) {
                    final n = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
                    return (n == null || n < 0) ? tr(context, 'Enter a valid number', 'أدخل رقماً صحيحاً') : null;
                  },
                ),
              ),
            ]),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr(context, 'Visible in the gallery', 'ظاهر في المعرض')),
              value: _visible,
              onChanged: (v) => setState(() => _visible = v),
            ),
            const SizedBox(height: 16),
            _busy
                ? const Center(child: CircularProgressIndicator())
                : FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: dark ? DC.mint : DC.ink, foregroundColor: dark ? DC.ink : Colors.white, minimumSize: const Size.fromHeight(50)),
                    onPressed: _save,
                    child: Text(tr(context, 'Save artwork', 'حفظ العمل الفني')),
                  ),
          ]),
        ),
      ),
    );
  }
}
