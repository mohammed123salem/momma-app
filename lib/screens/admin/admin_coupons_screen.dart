import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/coupon.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import 'edit_coupon_screen.dart';

// قائمة الكوبونات للمدير، مع عدد مرات استخدام كل واحد.
class AdminCouponsScreen extends StatefulWidget {
  const AdminCouponsScreen({super.key});

  @override
  State<AdminCouponsScreen> createState() => _AdminCouponsScreenState();
}

class _AdminCouponsScreenState extends State<AdminCouponsScreen> {
  late Stream<List<Coupon>> _coupons = StoreService.instance.watchCoupons();

  void _open([Coupon? coupon]) =>
      openScreen<void>(context, EditCouponScreen(coupon: coupon));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: context.tr('admin_coupons')),
            Expanded(
              child: StreamBuilder<List<Coupon>>(
                stream: _coupons,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return EmptyState(
                      icon: Icons.cloud_off_outlined,
                      title: context.tr('load_failed'),
                      message: context.tr('load_failed_text'),
                      buttonLabel: context.tr('retry'),
                      onPressed: () => setState(
                        () => _coupons = StoreService.instance.watchCoupons(),
                      ),
                    );
                  }
                  final coupons = snapshot.data;
                  if (coupons == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (coupons.isEmpty) {
                    return EmptyState(
                      icon: Icons.local_offer_outlined,
                      title: context.tr('coupons_empty'),
                      message: context.tr('coupons_empty_text'),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: coupons.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) => _buildRow(coupons[index]),
                  );
                },
              ),
            ),
            BottomPanel(
              children: [
                AppButton(label: context.tr('coupon_add'), onPressed: _open),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(Coupon coupon) {
    final c = context.colors;
    // null: شغال وما في إشي نحكيه.
    final problem = !coupon.active
        ? 'coupon_off'
        : coupon.isExpired(DateTime.now())
            ? 'coupon_expired'
            : coupon.isFull
                ? 'coupon_full'
                : null;
    final limit = coupon.maxUses;
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(coupon),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(coupon.code, style: context.text.item),
                    Text(
                      context.tr('coupon_gives', {'value': couponValue(coupon)}),
                      style: context.text.small,
                    ),
                    Text(
                      limit == null
                          ? context.tr('coupon_used', {'n': coupon.used})
                          : context.tr(
                              'coupon_used_of',
                              {'n': coupon.used, 'max': limit},
                            ),
                      style: context.text.small,
                    ),
                    if (problem != null)
                      Text(
                        context.tr(problem),
                        style: context.text.label.copyWith(color: c.accent),
                      ),
                  ],
                ),
              ),
              Icon(Icons.edit_outlined, size: 20, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}
