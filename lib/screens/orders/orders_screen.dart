import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import 'order_details_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  // بنعمل الـ Stream مرة وحدة هون. لو عملناه جوا build كان بيتكرر مع كل رسم.
  late Stream<List<ShopOrder>> _orders = StoreService.instance.watchMyOrders();

  void _retry() =>
      setState(() => _orders = StoreService.instance.watchMyOrders());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: context.tr('orders')),
            Expanded(
              // StreamBuilder بيعيد الرسم لحاله كل ما توصل بيانات جديدة.
              child: OrdersStream(
                stream: _orders,
                onRetry: _retry,
                itemBuilder: _buildCard,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(ShopOrder order) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => openScreen<void>(context, OrderDetailsScreen(order: order)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colors.line, width: 1.5),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('order_id', {'id': order.id}),
                        style: context.text.item,
                      ),
                      Text(context.date(order.date), style: context.text.small),
                    ],
                  ),
                ),
                StatusTag(status: order.status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final item in order.items.take(3))
                        ProductThumb(
                          product: item.product,
                          width: 52,
                          height: 60,
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      context.itemCount(order.itemCount),
                      style: context.text.small,
                    ),
                    Text(money(order.total), style: context.text.price),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// قائمة طلبات مباشرة، بحالاتها: تحميل، خطأ، فاضية، جاهزة.
// بتستخدمها شاشة الزبون وشاشة الإدارة.
class OrdersStream extends StatelessWidget {
  const OrdersStream({
    super.key,
    required this.stream,
    required this.onRetry,
    required this.itemBuilder,
  });

  final Stream<List<ShopOrder>> stream;
  final VoidCallback onRetry;
  final Widget Function(ShopOrder order) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ShopOrder>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return EmptyState(
            icon: Icons.cloud_off_outlined,
            title: context.tr('load_failed'),
            message: context.tr('load_failed_text'),
            buttonLabel: context.tr('retry'),
            onPressed: onRetry,
          );
        }
        final orders = snapshot.data;
        if (orders == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (orders.isEmpty) {
          return EmptyState(
            icon: Icons.inventory_2_outlined,
            title: context.tr('no_orders'),
            message: context.tr('no_orders_text'),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          itemCount: orders.length,
          separatorBuilder: (context, index) => const SizedBox(height: 14),
          itemBuilder: (context, index) => itemBuilder(orders[index]),
        );
      },
    );
  }
}
