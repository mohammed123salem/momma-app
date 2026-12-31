import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../services/app_exception.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import '../orders/orders_screen.dart';
import 'admin_coupons_screen.dart';
import 'admin_delivery_screen.dart';
import 'admin_errors_screen.dart';
import 'admin_products_screen.dart';

// شاشة المدير: المنتجات والمخزون والتوصيل والكوبونات، ومتابعة طلبات كل الزبائن.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late Stream<List<ShopOrder>> _orders = StoreService.instance.watchAllOrders();

  Future<void> _setStatus(ShopOrder order, OrderStatus status) async {
    try {
      // ما في داعي لـ setState: الـ Stream بيجيب الحالة الجديدة لحاله.
      await StoreService.instance.setOrderStatus(order, status);
    } on AppException catch (e) {
      if (mounted) showMessage(context, context.tr(e.messageKey));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(title: context.tr('admin')),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildLink(
                        Icons.checkroom,
                        'admin_products',
                        const AdminProductsScreen(),
                      ),
                      const SizedBox(width: 10),
                      _buildLink(
                        Icons.local_shipping_outlined,
                        'admin_delivery',
                        const AdminDeliveryScreen(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildLink(
                        Icons.local_offer_outlined,
                        'admin_coupons',
                        const AdminCouponsScreen(),
                      ),
                      const SizedBox(width: 10),
                      _buildLink(
                        Icons.bug_report_outlined,
                        'admin_errors',
                        const AdminErrorsScreen(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(context.tr('admin_orders'), style: context.text.h2),
                ],
              ),
            ),
            Expanded(
              child: OrdersStream(
                stream: _orders,
                onRetry: () => setState(
                  () => _orders = StoreService.instance.watchAllOrders(),
                ),
                itemBuilder: _buildOrder,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // مربعات صغيرة، عشان الطلبات تضل ظاهرة تحتها.
  Widget _buildLink(IconData icon, String titleKey, Widget screen) {
    final c = context.colors;
    return Expanded(
      child: Material(
        color: c.soft,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => openScreen<void>(context, screen),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: c.accent),
                const SizedBox(height: 8),
                Text(
                  context.tr(titleKey),
                  style: context.text.item,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrder(ShopOrder order) {
    final zone = order.zone;
    final contact = [
      order.customer,
      order.phone,
      if (zone != null) context.zoneName(zone),
      order.address,
    ]
        .where((text) => text.isNotEmpty)
        .join('\n');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.line, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('order_id', {'id': order.id}),
                  style: context.text.item,
                ),
              ),
              Text(money(order.total), style: context.text.price),
            ],
          ),
          Text(context.date(order.date), style: context.text.small),
          const SizedBox(height: 8),
          Text(contact, style: context.text.small),
          const SizedBox(height: 8),
          for (final item in order.items)
            Text(
              '${item.quantity} × ${context.productName(item.product)}, '
              '${context.sizeName(item.size)}',
              style: context.text.label,
            ),
          if (order.coupon case final code?)
            Text(
              '$code: \u200E-${money(order.discount)}',
              style: context.text.small,
            ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final status in OrderStatus.values)
                ChoiceButton(
                  label: context.tr('st_${status.name}'),
                  selected: order.status == status,
                  onPressed: () => _setStatus(order, status),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
