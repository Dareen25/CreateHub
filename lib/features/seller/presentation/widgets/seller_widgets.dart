import 'package:flutter/material.dart';
import '../../../discovery/presentation/discovery_style.dart';
import '../cubit/seller_cubit.dart';
import '../../data/seller_repository.dart';

String statusLabel(BuildContext c, ListingStatus s) => switch (s) {
      ListingStatus.draft => tr(c, 'Draft', 'مسودة'),
      ListingStatus.pending => tr(c, 'Pending approval', 'قيد المراجعة'),
      ListingStatus.published => tr(c, 'Published', 'منشور'),
      ListingStatus.rejected => tr(c, 'Rejected', 'مرفوض'),
      ListingStatus.hidden => tr(c, 'Hidden', 'مخفي'),
    };

Color statusColor(ListingStatus s) => switch (s) {
      ListingStatus.draft => const Color(0xFF8A8580),
      ListingStatus.pending => const Color(0xFFD99A1E),
      ListingStatus.published => const Color(0xFF2E9E6B),
      ListingStatus.rejected => DC.red,
      ListingStatus.hidden => const Color(0xFF76909C),
    };

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.color});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
        child: Text(label, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color)),
      );
}

/// Small number card on top of the dashboard.
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.value, required this.label});
  final int value;
  final String label;
  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: dark ? DC.ink : Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Column(children: [
          Text('$value', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(fontSize: 10.5)),
        ]),
      ),
    );
  }
}

class SegToggle extends StatelessWidget {
  const SegToggle({super.key, required this.left, required this.right, required this.rightSelected, required this.onChanged});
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

/// One row in the seller list (used for products and artworks).
class ListingCard extends StatelessWidget {
  const ListingCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.badge,
    this.imageUrl,
    this.note,
    required this.menu,
    required this.onSelected,
    required this.onTap,
  });
  final String title, subtitle;
  final StatusBadge badge;
  final String? imageUrl, note;
  final List<PopupMenuEntry<String>> menu;
  final ValueChanged<String> onSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: dark ? DC.darkCard : DC.lightCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: dark ? Colors.white10 : Colors.black12),
        ),
        child: Column(children: [
          Row(children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: dark ? const Color(0xFF2E2D2B) : const Color(0xFFF1ECE6),
                borderRadius: BorderRadius.circular(12),
                image: imageUrl == null ? null : DecorationImage(image: imageProviderFor(imageUrl!), fit: BoxFit.cover),
              ),
              child: imageUrl == null ? const Icon(Icons.image_outlined, color: Colors.grey) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
                const SizedBox(height: 6),
                badge,
              ]),
            ),
            PopupMenuButton<String>(itemBuilder: (_) => menu, onSelected: onSelected),
          ]),
          if (note != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: DC.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
              child: Text(note!, style: const TextStyle(fontSize: 11, color: DC.red)),
            ),
        ]),
      ),
    );
  }
}

/// Image strip used by both forms: existing urls + newly picked bytes.
class ImageStrip extends StatelessWidget {
  const ImageStrip({
    super.key,
    required this.urls,
    required this.picked,
    required this.max,
    required this.onAdd,
    required this.onRemoveUrl,
    required this.onRemovePicked,
  });
  final List<String> urls;
  final List<PickedImage> picked;
  final int max;
  final VoidCallback onAdd;
  final void Function(int) onRemoveUrl, onRemovePicked;

  Widget _thumb(Widget img, VoidCallback onRemove) => Stack(clipBehavior: Clip.none, children: [
        ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(width: 78, height: 78, child: img)),
        PositionedDirectional(
          top: -6,
          end: -6,
          child: GestureDetector(
            onTap: onRemove,
            child: const CircleAvatar(radius: 10, backgroundColor: DC.red, child: Icon(Icons.close, size: 12, color: Colors.white)),
          ),
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final total = urls.length + picked.length;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(top: 6, right: 6),
      child: Row(children: [
        for (var i = 0; i < urls.length; i++) Padding(padding: const EdgeInsetsDirectional.only(end: 12), child: _thumb(Image(image: imageProviderFor(urls[i]), fit: BoxFit.cover), () => onRemoveUrl(i))),
        for (var i = 0; i < picked.length; i++) Padding(padding: const EdgeInsetsDirectional.only(end: 12), child: _thumb(Image.memory(picked[i].bytes, fit: BoxFit.cover), () => onRemovePicked(i))),
        if (total < max)
          GestureDetector(
            onTap: onAdd,
            child: Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: dark ? DC.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: dark ? Colors.white24 : Colors.black26),
              ),
              child: const Icon(Icons.add_photo_alternate_outlined),
            ),
          ),
      ]),
    );
  }
}

InputDecoration fieldDecoration(BuildContext context, String label, {String? hint, String? suffix}) {
  final dark = isDark(context);
  return InputDecoration(
    labelText: label,
    hintText: hint,
    suffixText: suffix,
    filled: true,
    fillColor: dark ? DC.darkCard : Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
  );
}

Widget sectionLabel(String t) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
    );

void snack(BuildContext c, String msg) {
  final m = ScaffoldMessenger.maybeOf(c);
  m?.hideCurrentSnackBar();
  m?.showSnackBar(SnackBar(content: Text(msg), duration: const Duration(milliseconds: 1600)));
}
