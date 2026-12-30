import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../services/app_exception.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import 'edit_product_screen.dart';

// قائمة المنتجات للمدير، مع الكمية الموجودة من كل واحد.
class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  late Stream<List<Product>> _products = StoreService.instance.watchProducts();
  bool _uploading = false;

  void _open([Product? product]) =>
      openScreen<void>(context, EditProductScreen(product: product));

  Future<void> _uploadSamples() async {
    setState(() => _uploading = true);
    try {
      await StoreService.instance.uploadSampleProducts();
    } on AppException catch (e) {
      if (mounted) showMessage(context, context.tr(e.messageKey));
    }
    if (mounted) setState(() => _uploading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: context.tr('admin_products')),
            Expanded(
              child: StreamBuilder<List<Product>>(
                stream: _products,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return EmptyState(
                      icon: Icons.cloud_off_outlined,
                      title: context.tr('load_failed'),
                      message: context.tr('load_failed_text'),
                      buttonLabel: context.tr('retry'),
                      onPressed: () => setState(
                        () => _products = StoreService.instance.watchProducts(),
                      ),
                    );
                  }
                  final products = snapshot.data;
                  if (products == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (products.isEmpty) return _buildEmpty();
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: products.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) => _buildRow(products[index]),
                  );
                },
              ),
            ),
            BottomPanel(
              children: [
                AppButton(
                  label: context.tr('product_add'),
                  onPressed: _open,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() => _uploading
      ? const Center(child: CircularProgressIndicator())
      : EmptyState(
          icon: Icons.checkroom,
          title: context.tr('shop_empty'),
          message: context.tr('admin_empty_text'),
          buttonLabel: context.tr('admin_seed'),
          onPressed: _uploadSamples,
        );

  Widget _buildRow(Product product) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _open(product),
      child: Row(
        children: [
          ProductThumb(product: product, width: 72, height: 84),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.productName(product), style: context.text.item),
                Text(money(product.price), style: context.text.small),
                Text(
                  _stockText(product),
                  style: context.text.label.copyWith(
                    color: product.soldOut
                        ? context.colors.accent
                        : context.colors.ink,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.edit_outlined, size: 20, color: context.colors.muted),
        ],
      ),
    );
  }

  // "M: 3 · L: 0"، أو "بلا حد" إذا المدير ما حدد ولا كمية.
  String _stockText(Product product) {
    if (product.stock.isEmpty) return context.tr('no_limit');
    if (product.soldOut) return context.tr('sold_out');
    final tracked = product.sizes.where(product.stock.containsKey);
    if (product.sizes.length == 1) {
      return context.tr('in_stock', {'n': product.stock[tracked.first]!});
    }
    // \u200E: عشان المقاس يضل قبل رقمه جوا الصفحة العربية.
    return '\u200E${tracked.map((s) => '$s: ${product.stock[s]}').join(' · ')}';
  }
}
