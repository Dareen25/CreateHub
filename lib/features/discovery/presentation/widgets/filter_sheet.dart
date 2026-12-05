import 'package:flutter/material.dart';
import '../../data/discovery_models.dart';
import '../discovery_style.dart';
import 'discovery_widgets.dart';

/// Returns the new filter, or null if dismissed.
Future<ProductFilter?> showFilterSheet(BuildContext context, ProductFilter current, List<ProductCategory> cats) {
  return showModalBottomSheet<ProductFilter>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _FilterSheet(initial: current.copy(), cats: cats),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial, required this.cats});
  final ProductFilter initial;
  final List<ProductCategory> cats;
  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late ProductFilter f = widget.initial;
  late RangeValues price = RangeValues(f.minPrice ?? 0, f.maxPrice ?? 2000);

  Widget _title(String t) => Padding(padding: const EdgeInsets.only(top: 14, bottom: 8), child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700)));

  @override
  Widget build(BuildContext context) {
    final sorts = {
      SortOption.relevance: tr(context, 'Relevance', 'الأنسب'),
      SortOption.priceLow: tr(context, 'Price: low to high', 'السعر: الأقل أولاً'),
      SortOption.priceHigh: tr(context, 'Price: high to low', 'السعر: الأعلى أولاً'),
      SortOption.rating: tr(context, 'Top rated', 'الأعلى تقييماً'),
    };
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 16),
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            _title(tr(context, 'Sort by', 'الترتيب')),
            Wrap(children: [
              for (final e in sorts.entries) ChipPill(label: e.value, selected: f.sort == e.key, onTap: () => setState(() => f.sort = e.key)),
            ]),
            if (widget.cats.isNotEmpty) ...[
              _title(tr(context, 'Category', 'القسم الفرعي')),
              Wrap(runSpacing: 8, children: [
                for (final c in widget.cats)
                  ChipPill(
                    label: tr(context, c.nameEn, c.nameAr),
                    selected: f.categoryId == c.id,
                    onTap: () => setState(() => f.categoryId = f.categoryId == c.id ? null : c.id),
                  ),
              ]),
            ],
            _title('${tr(context, 'Price', 'السعر')}: ${egp(context, price.start)} - ${egp(context, price.end)}'),
            RangeSlider(values: price, min: 0, max: 2000, divisions: 40, onChanged: (v) => setState(() => price = v)),
            _title(tr(context, 'Minimum rating', 'أقل تقييم')),
            Wrap(children: [
              for (final r in [0.0, 4.0, 4.5, 4.8])
                ChipPill(label: r == 0 ? tr(context, 'Any', 'الكل') : '$r+', selected: f.minRating == r, onTap: () => setState(() => f.minRating = r)),
            ]),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, ProductFilter()),
                  child: Text(tr(context, 'Reset', 'إعادة ضبط')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    f.minPrice = price.start > 0 ? price.start : null;
                    f.maxPrice = price.end < 2000 ? price.end : null;
                    Navigator.pop(context, f);
                  },
                  child: Text(tr(context, 'Apply', 'تطبيق')),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
