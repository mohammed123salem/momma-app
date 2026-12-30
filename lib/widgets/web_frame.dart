import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// على شاشة الكمبيوتر بنعرض التطبيق بعرض موبايل بنص الصفحة،
// لأن الشاشات مصممة للموبايل. على الموبايل نفسه ما بتعمل إشي.
class WebFrame extends StatelessWidget {
  const WebFrame({super.key, required this.child});

  static const _width = 440.0;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (!kIsWeb || media.size.width < 600) return child;

    return ColoredBox(
      color: context.colors.line,
      child: Center(
        child: SizedBox(
          width: _width,
          child: ClipRect(
            // بنخبر الشاشات إن العرض 440، مش عرض المتصفح كله.
            child: MediaQuery(
              data: media.copyWith(size: Size(_width, media.size.height)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
