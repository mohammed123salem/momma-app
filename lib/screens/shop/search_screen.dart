import 'package:flutter/material.dart';

import '../../data/mock_products.dart';
import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/product_card.dart';
import 'filter_sheet.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.onOpen,
    required this.onChanged,
  });

  final OpenProduct onOpen;
  final VoidCallback onChanged;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  ProductFilter _filter = const ProductFilter();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _update(ProductFilter filter) => setState(() => _filter = filter);

  void _clearQuery() {
    _query.clear();
    _update(_filter.copyWith(query: ''));
  }

  void _resetAll() {
    _query.clear();
    _update(const ProductFilter());
  }

  Future<void> _openFilter() async {
    FocusScope.of(context).unfocus();
    final result = await showFilterSheet(context, _filter);
    if (result != null && mounted) _update(result);
  }

  @override
  Widget build(BuildContext context) {
    final results = StoreService.instance.find(_filter);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabTitle(context.tr('search')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _query,
                  textInputAction: TextInputAction.search,
                  onChanged: (text) => _update(_filter.copyWith(query: text)),
                  decoration: InputDecoration(
                    hintText: context.tr('search_hint'),
                    prefixIcon: Icon(Icons.search, color: context.colors.muted),
                    suffixIcon: _query.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: context.tr('clear'),
                            icon: const Icon(Icons.close),
                            onPressed: _clearQuery,
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // النقطة بتظهر لما يكون في فلتر شغال.
              Badge(
                isLabelVisible: _filter.isActive,
                backgroundColor: context.colors.primary,
                smallSize: 10,
                child: SquareIconButton(
                  icon: Icons.tune,
                  tooltip: context.tr('filter'),
                  onPressed: _openFilter,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        CategoryChips(
          categories: categories,
          selected: _filter.category,
          onSelected: (value) => _update(_filter.copyWith(category: value)),
        ),
        Expanded(
          child: results.isEmpty
              ? EmptyState(
                  icon: Icons.search_off,
                  title: context.tr('no_results'),
                  message: context.tr('no_results_text'),
                  buttonLabel: context.tr('reset_filters'),
                  onPressed: _resetAll,
                )
              : ListView(
                  primary: false,
                  // الكيبورد بيتسكر لما المستخدم ينزل بالنتائج.
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.only(top: 16, bottom: 24),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                      child: Text(
                        context.itemCount(results.length),
                        style: context.text.small,
                      ),
                    ),
                    ProductGrid(
                      products: results,
                      heroPrefix: 'search',
                      onOpen: widget.onOpen,
                      onChanged: widget.onChanged,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
