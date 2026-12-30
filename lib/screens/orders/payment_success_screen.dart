import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/stitch_pattern.dart';
import 'order_details_screen.dart';

class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key, required this.order});

  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              color: AppColors.brand,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Positioned.fill(
                    child: StitchPattern(
                      animate: true,
                      radii: [90, 130, 170, 210, 250, 290],
                      colors: [
                        Colors.white,
                        AppColors.butter,
                        AppColors.brandLight,
                      ],
                    ),
                  ),
                  Container(
                    width: 92,
                    height: 92,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 52,
                      color: AppColors.brand,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.tr('order_placed'),
                    style: context.text.display,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.tr('order_placed_text', {'id': order.id}),
                    style: context.text.body.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 32),
                  AppButton(
                    label: context.tr('view_order'),
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => OrderDetailsScreen(order: order),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: context.tr('keep_shopping'),
                    outlined: true,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
