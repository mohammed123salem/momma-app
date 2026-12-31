import 'package:flutter/material.dart';

import '../../config.dart';
import '../../l10n/strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/stitch_pattern.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final body = context.text.body.copyWith(fontSize: 17);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero, // عشان اللون يوصل لأعلى الشاشة
        children: [
          Container(
            height: 330,
            color: AppColors.brand,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: StitchPattern(
                    animate: true,
                    center: AlignmentDirectional(0.54, -0.2),
                    radii: [40, 80, 120, 160, 200, 240],
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: AppBackButton(background: context.colors.surface),
                  ),
                ),
                PositionedDirectional(
                  start: 24,
                  bottom: 24,
                  child: Text(
                    'momma',
                    style: context.text.logo(62, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('tagline'), style: context.text.h1),
                const SizedBox(height: 14),
                Text(context.tr('about_text1'), style: body),
                const SizedBox(height: 14),
                Text(context.tr('about_text2'), style: body),
                const SizedBox(height: 14),
                Text(
                  context.tr('version', {'v': appVersion}),
                  style: context.text.small,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
