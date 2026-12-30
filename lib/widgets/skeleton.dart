import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/helpers.dart';

// هيكل رمادي بيظهر وقت التحميل بنفس شكل المحتوى الجاي،
// وهيك الشاشة ما بتنط لما توصل البيانات.
class ShopSkeleton extends StatefulWidget {
  const ShopSkeleton({super.key});

  @override
  State<ShopSkeleton> createState() => _ShopSkeletonState();
}

class _ShopSkeletonState extends State<ShopSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    lowerBound: 0.45,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _controller.stop();
    } else {
      _controller.repeat(reverse: true); // نبض: بتخف وبترجع
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _box({double? width, double? height, double radius = 14}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.line,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: ListView(
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _box(width: 120, height: 34),
          ),
          const SizedBox(height: 24),
          _box(height: 172, radius: 18),
          const SizedBox(height: 18),
          Row(
            children: [
              for (final width in [60.0, 90.0, 70.0]) ...[
                _box(width: width, height: 44, radius: 12),
                const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 24),
          for (var row = 0; row < 2; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Row(
                children: [
                  Expanded(child: _box(height: 230)),
                  const SizedBox(width: 14),
                  Expanded(child: _box(height: 230)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
