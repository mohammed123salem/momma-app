import 'package:flutter/material.dart';

import '../../data/privacy_policy.dart';
import '../../l10n/strings.dart';
import '../../services/settings_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final index = SettingsService.instance.language == 'ar' ? 1 : 0;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: context.tr('privacy')),
            Expanded(
              // عشان المستخدم يقدر ينسخ الإيميل.
              child: SelectionArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                  children: [
                    for (final section in privacyPolicy) ...[
                      Text(section.title[index], style: context.text.h2),
                      const SizedBox(height: 6),
                      Text(section.body[index], style: context.text.body),
                      const SizedBox(height: 24),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
