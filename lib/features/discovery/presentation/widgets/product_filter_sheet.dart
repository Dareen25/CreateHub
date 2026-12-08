import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/discovery_logic.dart';
import 'sort_labels.dart';

/// Bottom sheet for sort + price + stock + rating. Returns the new query,
/// or null if dismissed. Text / section / category are kept from [current].
Future<ProductQuery?> showProductFilterSheet(
  BuildContext context,
  ProductQuery current,
) => showModalBottomSheet<ProductQuery>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _ProductFilterSheet(initial: current),
);

class _ProductFilterSheet extends StatefulWidget {
  const _ProductFilterSheet({required this.initial});

  final ProductQuery initial;

  @override
  State<_ProductFilterSheet> createState() => _ProductFilterSheetState();
}

class _ProductFilterSheetState extends State<_ProductFilterSheet> {
  late final TextEditingController _min;
  late final TextEditingController _max;
  late ProductSort _sort;
  late bool _inStockOnly;
  late double _minRating;

  @override
  void initState() {
    super.initState();
    final q = widget.initial;
    _min = TextEditingController(text: _show(q.minPrice));
    _max = TextEditingController(text: _show(q.maxPrice));
    _sort = q.sort;
    _inStockOnly = q.inStockOnly;
    _minRating = q.minRating;
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  static String _show(double? value) {
    if (value == null) return '';
    return value % 1 == 0 ? value.toInt().toString() : value.toString();
  }

  /// Accepts Arabic-Indic digits too.
  static double? _parse(String raw) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final buffer = StringBuffer();
    for (final rune in raw.trim().split('')) {
      final index = arabic.indexOf(rune);
      buffer.write(index >= 0 ? '$index' : rune);
    }
    return double.tryParse(buffer.toString().replaceAll(',', '.'));
  }

  void _reset() => setState(() {
    _min.clear();
    _max.clear();
    _sort = ProductSort.featured;
    _inStockOnly = false;
    _minRating = 0;
  });

  void _apply() {
    var low = _parse(_min.text);
    var high = _parse(_max.text);
    if (low != null && high != null && low > high) {
      final swap = low;
      low = high;
      high = swap;
    }
    final q = widget.initial;
    Navigator.of(context).pop(
      ProductQuery(
        text: q.text,
        section: q.section,
        categoryId: q.categoryId,
        minPrice: low,
        maxPrice: high,
        inStockOnly: _inStockOnly,
        minRating: _minRating,
        sort: _sort,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.sortBy, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final sort in ProductSort.values)
                  ChoiceChip(
                    label: Text(productSortLabel(l10n, sort)),
                    selected: _sort == sort,
                    onSelected: (_) => setState(() => _sort = sort),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l10n.priceRange, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _min,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.minPrice,
                      suffixText: l10n.currencyEgp,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _max,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.maxPrice,
                      suffixText: l10n.currencyEgp,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l10n.minRating, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final value in const [0.0, 3.0, 4.0])
                  ChoiceChip(
                    label: Text(
                      value == 0 ? l10n.anyRating : '${value.toInt()}+ ★',
                    ),
                    selected: _minRating == value,
                    onSelected: (_) => setState(() => _minRating = value),
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.inStockOnly),
              value: _inStockOnly,
              onChanged: (value) => setState(() => _inStockOnly = value),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _reset,
                    child: Text(l10n.resetFilters),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _apply,
                    child: Text(l10n.applyFilters),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
