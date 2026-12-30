import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

// خط تتبع الطلب: تجهيز، في الطريق، وصل.
class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.status});

  final OrderStatus status;

  static const _steps = [
    OrderStatus.preparing,
    OrderStatus.onTheWay,
    OrderStatus.delivered,
  ];
  static const _icons = [
    Icons.inventory_2_outlined,
    Icons.local_shipping_outlined,
    Icons.home_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _steps.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    // نص الخط اللي قبل الدائرة، ومخفي بأول خطوة.
                    _line(c, i > 0, i <= status.index),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i <= status.index ? c.primary : c.soft,
                      ),
                      child: Icon(
                        _icons[i],
                        size: 22,
                        color: i <= status.index ? Colors.white : c.muted,
                      ),
                    ),
                    // ونص الخط اللي بعدها، ومخفي بآخر خطوة.
                    _line(c, i < _steps.length - 1, i < status.index),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr('st_${_steps[i].name}'),
                  textAlign: TextAlign.center,
                  style: context.text.small.copyWith(
                    fontSize: 13,
                    fontWeight:
                        i == status.index ? FontWeight.w700 : FontWeight.w400,
                    color: i <= status.index ? c.ink : c.muted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _line(AppColors c, bool visible, bool done) {
    return Expanded(
      child: Container(
        height: 3,
        color: !visible
            ? Colors.transparent
            : done
                ? c.primary
                : c.line,
      ),
    );
  }
}
