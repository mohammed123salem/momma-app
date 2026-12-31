import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/coupon.dart';
import '../../services/app_exception.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';

// خانة كود الخصم بصفحة الدفع. بعد ما ينقبل الكود، بتتبدّل بسطر فيه زر إزالة.
class CouponField extends StatefulWidget {
  const CouponField({super.key, required this.enabled, required this.onChanged});

  final bool enabled; // false وقت إرسال الطلب
  final VoidCallback onChanged;

  @override
  State<CouponField> createState() => _CouponFieldState();
}

class _CouponFieldState extends State<CouponField> {
  final _code = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    if (_loading || !widget.enabled) return;
    final code = Coupon.cleanCode(_code.text);
    if (!Coupon.codePattern.hasMatch(code)) {
      showMessage(context, context.tr('err_coupon'));
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await StoreService.instance.applyCoupon(code);
      _code.clear();
    } on AppException catch (e) {
      if (mounted) showMessage(context, context.tr(e.messageKey));
    }
    if (!mounted) return;
    setState(() => _loading = false);
    widget.onChanged();
  }

  void _remove() {
    StoreService.instance.coupon = null;
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final coupon = StoreService.instance.coupon;
    if (coupon != null) return _buildApplied(coupon);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AppTextField(
            label: context.tr('coupon_enter'),
            hint: 'MOMMA10',
            controller: _code,
            isLast: true,
            onSubmit: _apply,
          ),
        ),
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.only(top: 25),
          child: SizedBox(
            width: 104,
            child: AppButton(
              label: context.tr('coupon_apply'),
              outlined: true,
              loading: _loading,
              onPressed: widget.enabled ? _apply : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildApplied(Coupon coupon) {
    final c = context.colors;
    final missing = coupon.minSubtotal - StoreService.instance.cartSubtotal;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.local_offer_outlined, color: c.accent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(coupon.code, style: context.text.item),
                Text(
                  // السلة أقل من الحد: الكوبون بيستنى لحد ما يضيف كمان.
                  missing > 0
                      ? context.tr('coupon_missing', {'price': money(missing)})
                      : context.tr(
                          'coupon_gives',
                          {'value': couponValue(coupon)},
                        ),
                  style: context.text.small.copyWith(
                    color: missing > 0 ? c.accent : null,
                  ),
                ),
              ],
            ),
          ),
          SquareIconButton(
            icon: Icons.close,
            tooltip: context.tr('remove', {'name': coupon.code}),
            onPressed: widget.enabled ? _remove : null,
          ),
        ],
      ),
    );
  }
}
