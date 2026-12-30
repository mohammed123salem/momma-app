import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';

// بتفتح نافذة من تحت، وبترجع الفلتر الجديد، أو null إذا تسكّرت بدون اختيار.
Future<ProductFilter?> showFilterSheet(
  BuildContext context,
  ProductFilter current,
) {
  return showModalBottomSheet<ProductFilter>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.colors.background,
    builder: (_) => _FilterSheet(current: current),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.current});

  final ProductFilter current;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  // نسخة مؤقتة: ما بتأثر على النتائج إلا لما يضغط "عرض النتائج".
  late ProductFilter _filter = widget.current;

  static const _labels = {
    SortBy.newest: 'sort_newest',
    SortBy.priceLow: 'sort_low',
    SortBy.priceHigh: 'sort_high',
  };

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('filter'), style: context.text.title),
            const SizedBox(height: 20),
            Text(context.tr('sort_by'), style: context.text.label),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final sort in SortBy.values)
                  ChoiceButton(
                    label: context.tr(_labels[sort]!),
                    selected: _filter.sort == sort,
                    onPressed: () =>
                        setState(() => _filter = _filter.copyWith(sort: sort)),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              context.tr('price_up_to', {'price': money(_filter.maxPrice)}),
              style: context.text.label,
            ),
            Slider(
              min: 20,
              max: ProductFilter.highestPrice.toDouble(),
              divisions: 10,
              value: _filter.maxPrice.toDouble(),
              label: money(_filter.maxPrice),
              onChanged: (value) => setState(
                () => _filter = _filter.copyWith(maxPrice: value.round()),
              ),
            ),
            const SizedBox(height: 14),
            AppButton(
              label: context.tr('show_results'),
              onPressed: () => Navigator.pop(context, _filter),
            ),
            const SizedBox(height: 10),
            AppButton(
              label: context.tr('reset_filters'),
              outlined: true,
              // بنرجّع السعر والترتيب بس، والبحث والقسم بيضلوا.
              onPressed: () => Navigator.pop(
                context,
                ProductFilter(query: _filter.query, category: _filter.category),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
