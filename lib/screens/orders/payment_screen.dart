import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../services/app_exception.dart';
import '../../services/auth_service.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import '../profile/edit_profile_screen.dart';
import 'coupon_field.dart';
import 'payment_success_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethod _method = PaymentMethod.cash;
  bool _loading = false;

  String get _address => AuthService.instance.currentUser?.address ?? '';

  Future<void> _editAddress() async {
    await openScreen<void>(context, const EditProfileScreen());
    if (mounted) setState(() {});
  }

  Future<void> _placeOrder() async {
    if (_address.isEmpty) {
      showMessage(context, context.tr('address_first'));
      return;
    }
    if (StoreService.instance.shippingFee == null) {
      showMessage(context, context.tr('zone_first'));
      return;
    }
    setState(() => _loading = true);
    try {
      final order = await StoreService.instance.placeOrder(
        payment: _method,
        address: _address,
      );
      if (!mounted) return;
      // بنبدّل شاشة الدفع بشاشة النجاح، وبنرجّع true للشاشة الأم.
      Navigator.pushReplacement<void, bool>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => PaymentSuccessScreen(order: order),
        ),
        result: true,
      );
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMessage(context, context.tr(e.messageKey));
      // كل اللي بالسلة انحذف من المتجر، فما ضل إشي ندفع حقه.
      if (StoreService.instance.cart.isEmpty) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreService.instance;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: context.tr('payment')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                children: [
                  Text(context.tr('deliver_to'), style: context.text.h2),
                  const SizedBox(height: 12),
                  _buildAddress(),
                  if (store.delivery.zones.isNotEmpty) ..._buildZones(store),
                  const SizedBox(height: 22),
                  Text(context.tr('pay_with'), style: context.text.h2),
                  const SizedBox(height: 12),
                  _buildOption(PaymentMethod.cash, Icons.payments_outlined),
                  const SizedBox(height: 12),
                  _buildOption(PaymentMethod.card, Icons.credit_card),
                  const SizedBox(height: 22),
                  Text(context.tr('coupon'), style: context.text.h2),
                  const SizedBox(height: 12),
                  CouponField(
                    enabled: !_loading,
                    onChanged: () => setState(() {}),
                  ),
                  const SizedBox(height: 22),
                  Text(context.tr('summary'), style: context.text.h2),
                  const SizedBox(height: 12),
                  PriceSummary(
                    subtotal: store.cartSubtotal,
                    shipping: store.shippingFee,
                    discount: store.discount,
                    leftForFree: store.delivery.leftForFree(store.cartSubtotal),
                  ),
                ],
              ),
            ),
            BottomPanel(
              children: [
                AppButton(
                  label: store.shippingFee == null
                      ? context.tr('zone_first')
                      : context.tr(
                          'place_order',
                          {'price': money(store.cartTotal)},
                        ),
                  loading: _loading,
                  onPressed: _placeOrder,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildZones(StoreService store) {
    // إذا وصل حد التوصيل المجاني، السعر ما عاد مهم.
    final isFree = store.delivery.freeOver != null &&
        store.delivery.leftForFree(store.cartSubtotal) == null;
    return [
      const SizedBox(height: 22),
      Text(context.tr('zone'), style: context.text.h2),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final zone in store.delivery.zones)
            ChoiceButton(
              label: isFree || zone.fee == 0
                  ? '${context.zoneName(zone)} · ${context.tr('free')}'
                  : '${context.zoneName(zone)} · ${money(zone.fee)}',
              selected: zone.id == store.zone?.id,
              onPressed: _loading
                  ? null
                  : () async {
                      await store.setZone(zone);
                      if (mounted) setState(() {});
                    },
            ),
        ],
      ),
    ];
  }

  Widget _buildAddress() {
    final c = context.colors;
    return Material(
      color: c.soft,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _editAddress,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.location_on_outlined, color: c.accent),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _address.isEmpty ? context.tr('add_address') : _address,
                  style: context.text.item.copyWith(fontSize: 15),
                ),
              ),
              Icon(Icons.edit_outlined, size: 20, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption(PaymentMethod method, IconData icon) {
    final c = context.colors;
    final selected = method == _method;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _method = method),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? c.accent : c.line,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: selected ? c.accent : c.ink),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('pay_${method.name}'),
                      style: context.text.item,
                    ),
                    Text(
                      context.tr('pay_${method.name}_text'),
                      style: context.text.small,
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? c.accent : c.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
