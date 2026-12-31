import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({
    super.key,
    required this.onChanged,
    required this.onCheckout,
    required this.onBrowse,
  });

  final VoidCallback onChanged;
  final VoidCallback onCheckout;
  final VoidCallback onBrowse;

  void _remove(BuildContext context, CartItem item) {
    final store = StoreService.instance;
    final index = store.cart.indexOf(item);
    store.removeFromCart(item);
    onChanged();
    // حذف بالغلط؟ زر "تراجع" بيرجّع المنتج.
    showMessage(
      context,
      context.tr('removed', {'name': context.productName(item.product)}),
      actionLabel: context.tr('undo'),
      onAction: () {
        store.restoreToCart(index, item);
        onChanged();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreService.instance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabTitle(context.tr('cart')),
        if (store.cart.isEmpty)
          Expanded(
            child: EmptyState(
              title: context.tr('cart_empty'),
              message: context.tr('cart_empty_text'),
              image: 'assets/images/canvas_tote.png',
              buttonLabel: context.tr('browse'),
              onPressed: onBrowse,
            ),
          )
        else ...[
          Expanded(
            child: ListView(
              primary: false,
              children: [
                for (final item in store.cart)
                  // Dismissible: اسحب السطر على الجنب عشان تحذفه.
                  Dismissible(
                    key: ValueKey(item.key),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => _remove(context, item),
                    background: Container(
                      color: context.colors.blush,
                      alignment: AlignmentDirectional.centerEnd,
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Icon(
                        Icons.delete_outline,
                        color: context.colors.accent,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: _buildItem(context, item),
                    ),
                  ),
              ],
            ),
          ),
          BottomPanel(
            children: [
              PriceSummary(
                subtotal: store.cartSubtotal,
                shipping: store.shippingFee,
                discount: store.discount,
                leftForFree: store.delivery.leftForFree(store.cartSubtotal),
              ),
              const SizedBox(height: 4),
              AppButton(
                label: context.tr('go_to_payment'),
                onPressed: store.cartInStock
                    ? onCheckout
                    : () => showMessage(context, context.tr('err_stock')),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildItem(BuildContext context, CartItem item) {
    final name = context.productName(item.product);
    final left = item.product.maxFor(item.size);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProductThumb(product: item.product, height: 116),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: context.text.item),
                        Text(
                          context.sizeLabel(item.size),
                          style: context.text.small,
                        ),
                        // الكمية قلّت من بعد ما أضاف المنتج.
                        if (!item.inStock)
                          Text(
                            left <= 0
                                ? context.tr('sold_out')
                                : context.tr('only_left', {'n': left}),
                            style: context.text.label
                                .copyWith(color: context.colors.accent),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: context.tr('remove', {'name': name}),
                    icon: Icon(
                      Icons.delete_outline,
                      color: context.colors.muted,
                    ),
                    onPressed: () => _remove(context, item),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  QuantityPicker(
                    quantity: item.quantity,
                    max: left,
                    onChanged: (value) {
                      StoreService.instance.setQuantity(item, value);
                      onChanged();
                    },
                  ),
                  Text(money(item.total), style: context.text.price),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
