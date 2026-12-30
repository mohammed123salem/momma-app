import 'package:flutter/material.dart';

import '../../data/mock_products.dart';
import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/product_card.dart';
import '../../widgets/stitch_pattern.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpen,
    required this.onChanged,
    required this.onSearch,
    required this.onReload,
  });

  final OpenProduct onOpen;
  final VoidCallback onChanged;
  final VoidCallback onSearch;
  final Future<void> Function() onReload;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _category = 'All';

  @override
  Widget build(BuildContext context) {
    final products =
        StoreService.instance.find(ProductFilter(category: _category));
    return RefreshIndicator(
      onRefresh: widget.onReload, // اسحب لتحت للتحديث
      child: ListView(
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            child: Row(
              children: [
                Text('momma', style: context.text.logo(30)),
                const Spacer(),
                SquareIconButton(
                  icon: Icons.search,
                  tooltip: context.tr('search'),
                  onPressed: widget.onSearch,
                ),
              ],
            ),
          ),
          const _Banner(),
          const SizedBox(height: 18),
          CategoryChips(
            categories: categories,
            selected: _category,
            onSelected: (value) => setState(() => _category = value),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: Text(
              context.tr(_category == 'All' ? 'new_in' : 'cat_$_category'),
              style: context.text.h2,
            ),
          ),
          if (products.isEmpty)
            EmptyState(
              icon: Icons.checkroom,
              title: context.tr('shop_empty'),
              message: context.tr('shop_empty_text'),
            ),
          ProductGrid(
            products: products,
            heroPrefix: 'home',
            onOpen: widget.onOpen,
            onChanged: widget.onChanged,
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      constraints: const BoxConstraints(minHeight: 172),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.brand,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: StitchPattern(
              // Directional: بالعربي الزخرفة بتنتقل للشمال لحالها.
              center: AlignmentDirectional(0.66, 0),
              radii: [40, 70, 100, 130],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: 150,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('banner_title'),
                    style: context.text.h2
                        .copyWith(fontSize: 26, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.tr('banner_text'),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
