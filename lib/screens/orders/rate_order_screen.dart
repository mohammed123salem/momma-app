import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../services/app_exception.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';

class RateOrderScreen extends StatefulWidget {
  const RateOrderScreen({super.key, required this.order});

  final ShopOrder order;

  @override
  State<RateOrderScreen> createState() => _RateOrderScreenState();
}

class _RateOrderScreenState extends State<RateOrderScreen> {
  final _review = TextEditingController();
  int _stars = 0;
  bool _loading = false;

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_stars == 0) {
      showMessage(context, context.tr('rate_pick'));
      return;
    }
    setState(() => _loading = true);
    try {
      await StoreService.instance.rateOrder(widget.order, _stars, _review.text);
      if (!mounted) return;
      showMessage(context, context.tr('rate_saved'));
      Navigator.pop(context);
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMessage(context, context.tr(e.messageKey));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: context.tr('rate_order')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final item in widget.order.items)
                        ProductThumb(
                          product: item.product,
                          width: 100,
                          height: 120,
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(context.tr('rate_title'), style: context.text.display),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 1; i <= 5; i++)
                        IconButton(
                          tooltip: context.tr('stars', {'n': i}),
                          iconSize: 42,
                          padding: EdgeInsets.zero,
                          onPressed: () => setState(() => _stars = i),
                          icon: AnimatedScale(
                            scale: i <= _stars ? 1.1 : 1,
                            duration: const Duration(milliseconds: 150),
                            child: Icon(
                              i <= _stars
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: AppColors.butter,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    label: context.tr('rate_more'),
                    hint: context.tr('rate_hint'),
                    controller: _review,
                    maxLines: 5,
                  ),
                ],
              ),
            ),
            BottomPanel(
              children: [
                AppButton(
                  label: context.tr('rate_send'),
                  loading: _loading,
                  onPressed: _send,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
