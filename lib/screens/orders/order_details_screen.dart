import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../services/app_exception.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import 'order_timeline.dart';
import 'rate_order_screen.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, required this.order});

  final ShopOrder order;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  // الطلب مباشر: لما المدير يغيّر الحالة، خط التتبع بيتحرك لحاله.
  late final Stream<ShopOrder> _live =
      StoreService.instance.watchOrder(widget.order.docId);

  Future<void> _cancel(ShopOrder order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _CancelDialog(orderId: order.id),
    );
    if (confirmed != true) return;
    try {
      await StoreService.instance.cancelOrder(order);
      if (!mounted) return;
      showMessage(context, context.tr('cancelled_msg', {'id': order.id}));
    } on AppException catch (e) {
      if (mounted) showMessage(context, context.tr(e.messageKey));
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ShopOrder>(
      stream: _live,
      initialData: widget.order, // بنعرضه فورًا لحد ما توصل النسخة المباشرة
      builder: (context, snapshot) => _buildPage(snapshot.data ?? widget.order),
    );
  }

  Widget _buildPage(ShopOrder order) {
    final text = context.text;
    // الإلغاء بس قبل ما يطلع الطلب، والتقييم بس بعد ما يوصل.
    final canCancel = order.status == OrderStatus.preparing;
    final canRate =
        order.status == OrderStatus.delivered && order.rating == null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: context.tr('order_id', {'id': order.id}),
              trailing: StatusTag(status: order.status),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                children: [
                  Text(
                    context.tr('placed_on', {'date': context.date(order.date)}),
                    style: text.small,
                  ),
                  const SizedBox(height: 18),
                  if (order.status != OrderStatus.cancelled) ...[
                    Text(context.tr('track'), style: text.h2),
                    const SizedBox(height: 14),
                    OrderTimeline(status: order.status),
                    const SizedBox(height: 18),
                  ],
                  Text(context.tr('items'), style: text.h2),
                  const SizedBox(height: 12),
                  for (final item in order.items) _buildItem(item),
                  const SizedBox(height: 4),
                  Text(context.tr('delivery'), style: text.h2),
                  const SizedBox(height: 4),
                  Text(order.address, style: text.body),
                  const SizedBox(height: 16),
                  Text(context.tr('payment'), style: text.h2),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('pay_${order.payment.name}'),
                    style: text.body,
                  ),
                  const SizedBox(height: 16),
                  PriceSummary(
                    subtotal: order.subtotal,
                    shipping: order.shipping,
                  ),
                  if (order.rating != null) ..._buildRating(order),
                ],
              ),
            ),
            if (canCancel)
              BottomPanel(
                children: [
                  AppButton(
                    label: context.tr('cancel_order'),
                    outlined: true,
                    onPressed: () => _cancel(order),
                  ),
                ],
              ),
            if (canRate)
              BottomPanel(
                children: [
                  AppButton(
                    label: context.tr('rate_order'),
                    onPressed: () => openScreen<void>(
                      context,
                      RateOrderScreen(order: order),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildRating(ShopOrder order) {
    return [
      const SizedBox(height: 8),
      Text(context.tr('your_rating'), style: context.text.h2),
      const SizedBox(height: 6),
      Semantics(
        label: context.tr('stars', {'n': order.rating!}),
        child: Row(
          children: [
            for (var i = 1; i <= 5; i++)
              Icon(
                i <= order.rating!
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                color: AppColors.butter,
              ),
          ],
        ),
      ),
      if (order.review.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(order.review, style: context.text.body),
      ],
    ];
  }

  Widget _buildItem(CartItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          ProductThumb(product: item.product, width: 80, height: 88),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.productName(item.product),
                  style: context.text.item,
                ),
                Text(
                  context.tr(
                    'size_value',
                    {'size': context.sizeName(item.size)},
                  ),
                  style: context.text.small,
                ),
                Text(
                  context.tr('quantity_value', {'n': item.quantity}),
                  style: context.text.small,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(money(item.total), style: context.text.price),
        ],
      ),
    );
  }
}

class _CancelDialog extends StatelessWidget {
  const _CancelDialog({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: context.colors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('cancel_title'), style: context.text.title),
            const SizedBox(height: 12),
            Text(
              context.tr('cancel_text', {'id': orderId}),
              style: context.text.body,
            ),
            const SizedBox(height: 20),
            AppButton(
              label: context.tr('cancel_yes'),
              onPressed: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: 10),
            AppButton(
              label: context.tr('cancel_no'),
              outlined: true,
              onPressed: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
  }
}
