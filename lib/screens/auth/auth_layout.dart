import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../main.dart';
import '../../services/settings_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

// الهيكل المشترك لشاشات الدخول.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.showBack = true,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          // على التابلت: النموذج ما بيتمدد لكل عرض الشاشة.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
              children: [
                Row(
                  children: [
                    if (showBack)
                      const AppBackButton()
                    else
                      Text('momma', style: context.text.logo(30)),
                    const Spacer(),
                    TextButton(
                      onPressed: () async {
                        await SettingsService.instance
                            .setLanguage(context.isArabic ? 'en' : 'ar');
                        if (context.mounted) MommaApp.refresh(context);
                      },
                      child: Text(
                        context.isArabic ? 'English' : 'العربية',
                        style: buttonTextStyle.copyWith(fontSize: 15),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(title, style: context.text.display),
                const SizedBox(height: 8),
                Text(subtitle, style: context.text.body),
                const SizedBox(height: 22),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// سطر "عندك حساب؟ سجّل دخول".
class AuthLink extends StatelessWidget {
  const AuthLink({
    super.key,
    required this.text,
    required this.action,
    required this.onPressed,
  });

  final String text;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(text, style: context.text.body.copyWith(fontSize: 15)),
        TextButton(
          onPressed: onPressed,
          child: Text(action, style: buttonTextStyle.copyWith(fontSize: 15)),
        ),
      ],
    );
  }
}
