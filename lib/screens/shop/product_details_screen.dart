import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import '../../widgets/product_card.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.heroTag,
  });

  final Product product;
  final String heroTag;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late String _size;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    // أول مقاس متوفر، ومنفضّل M لأنه الأكثر طلبًا.
    final available = product.sizes.where(product.isAvailable);
    _size = available.contains('M')
        ? 'M'
        : available.firstOrNull ?? product.sizes.first;
  }

  void _addToCart() {
    HapticFeedback.mediumImpact();
    StoreService.instance.addToCart(widget.product, _size, _quantity);
    Navigator.pop(context, true); // true: افتح السلة
  }

  Future<void> _openRelated(Product product, String heroTag) async {
    final added = await openScreen<bool>(
      context,
      ProductDetailsScreen(product: product, heroTag: heroTag),
    );
    if (!mounted) return;
    if (added == true) {
      Navigator.pop(context, true); // بنمرر النتيجة للشاشة اللي قبل
    } else {
      setState(() {}); // ممكن المفضلة تغيرت
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final surface = context.colors.surface;
    final screen = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  Stack(
                    children: [
                      Hero(
                        tag: widget.heroTag,
                        child: ProductImage(
                          product: product,
                          width: double.infinity,
                          height: min(420, screen.height * 0.5),
                          semanticLabel: context.productName(product),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AppBackButton(background: surface),
                            FavoriteButton(
                              product: product,
                              onChanged: () => setState(() {}),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: _buildInfo(product),
                  ),
                  _buildRelated(product),
                ],
              ),
            ),
            BottomPanel(
              children: [
                AppButton(
                  label: product.soldOut
                      ? context.tr('sold_out')
                      : context.tr(
                          'add_to_cart',
                          {'price': money(product.price * _quantity)},
                        ),
                  onPressed: product.soldOut ? null : _addToCart,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfo(Product product) {
    final left = product.stock[_size];
    final titleStyle = context.text.h1.copyWith(fontSize: 25);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(context.productName(product), style: titleStyle),
            ),
            const SizedBox(width: 12),
            Text(
              money(product.price),
              style: titleStyle.copyWith(color: context.colors.accent),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(context.productText(product), style: context.text.body),
        const SizedBox(height: 18),
        Text(context.tr('size'), style: context.text.label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final size in product.sizes)
              ChoiceButton(
                label: context.sizeName(size),
                selected: size == _size,
                onPressed: product.isAvailable(size)
                    ? () => setState(() {
                          _size = size;
                          _quantity = min(_quantity, product.maxFor(size));
                        })
                    : null,
              ),
          ],
        ),
        // تنبيه لما تقرب الكمية تخلص.
        if (left != null && left > 0 && left <= 5) ...[
          const SizedBox(height: 10),
          Text(
            context.tr('only_left', {'n': left}),
            style: context.text.label.copyWith(color: context.colors.accent),
          ),
        ],
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(context.tr('quantity'), style: context.text.label),
            QuantityPicker(
              quantity: _quantity,
              max: product.maxFor(_size),
              onChanged: (value) => setState(() => _quantity = value),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRelated(Product product) {
    final related = StoreService.instance.related(product);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: Text(context.tr('also_like'), style: context.text.h2),
        ),
        SizedBox(
          height: 232,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: related.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) => SizedBox(
              width: 146,
              child: ProductCard(
                product: related[index],
                heroPrefix: 'related-${product.id}',
                onOpen: _openRelated,
                onChanged: () => setState(() {}),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
