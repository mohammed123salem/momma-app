import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../main.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../services/settings_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import '../../widgets/notification_switch.dart';
import '../admin/admin_screen.dart';
import '../auth/sign_in_screen.dart';
import '../orders/orders_screen.dart';
import 'about_screen.dart';
import 'delete_account_screen.dart';
import 'edit_profile_screen.dart';
import 'privacy_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onFavorites,
    required this.onReload,
  });

  final VoidCallback onFavorites;
  final Future<void> Function() onReload;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _edit() async {
    await openScreen<void>(context, const EditProfileScreen());
    if (mounted) setState(() {});
  }

  Future<void> _openAdmin() async {
    await openScreen<void>(context, const AdminScreen());
    if (mounted) widget.onReload(); // ممكن المنتجات تغيرت
  }

  Future<void> _signOut() async {
    await AuthService.instance.signOut();
    if (mounted) openAndClear(context, const SignInScreen());
  }

  Future<void> _setLanguage(String code) async {
    await SettingsService.instance.setLanguage(code);
    // الإشعارات بتصير توصل باللغة الجديدة.
    unawaited(NotificationService.instance.refresh());
    if (mounted) MommaApp.refresh(context); // بترسم كل التطبيق من جديد
  }

  Future<void> _setTheme(ThemeMode mode) async {
    await SettingsService.instance.setThemeMode(mode);
    if (mounted) MommaApp.refresh(context);
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final settings = SettingsService.instance;
    final name = user?.name ?? '';
    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        Text(context.tr('profile'), style: context.text.h1),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: context.colors.soft,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              InitialAvatar(name: name, size: 64),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: context.text.item.copyWith(fontSize: 18)),
                    Text(user?.email ?? '', style: context.text.small),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildItem(Icons.edit_outlined, 'edit_profile', _edit),
        _buildItem(
          Icons.inventory_2_outlined,
          'orders',
          () => openScreen<void>(context, const OrdersScreen()),
        ),
        _buildItem(Icons.favorite_border, 'favorites', widget.onFavorites),
        _buildItem(
          Icons.info_outline,
          'about',
          () => openScreen<void>(context, const AboutScreen()),
        ),
        _buildItem(
          Icons.privacy_tip_outlined,
          'privacy',
          () => openScreen<void>(context, const PrivacyScreen()),
        ),
        // إخفاء الزر للترتيب بس. الحماية الحقيقية بقواعد Firestore.
        if (AuthService.instance.isAdmin)
          _buildItem(Icons.storefront_outlined, 'admin', _openAdmin),
        const SizedBox(height: 24),
        Text(context.tr('settings'), style: context.text.h2),
        const SizedBox(height: 14),
        _buildChoices('language', [
          ChoiceButton(
            label: 'English',
            selected: settings.language == 'en',
            onPressed: () => _setLanguage('en'),
          ),
          ChoiceButton(
            label: 'العربية',
            selected: settings.language == 'ar',
            onPressed: () => _setLanguage('ar'),
          ),
        ]),
        const SizedBox(height: 16),
        _buildChoices('appearance', [
          for (final mode in ThemeMode.values)
            ChoiceButton(
              label: context.tr('theme_${mode.name}'),
              selected: settings.themeMode == mode,
              onPressed: () => _setTheme(mode),
            ),
        ]),
        const SizedBox(height: 20),
        const NotificationSwitch(),
        const SizedBox(height: 28),
        AppButton(
          label: context.tr('sign_out'),
          outlined: true,
          onPressed: _signOut,
        ),
        // المدير ما بيقدر يحذف حسابه من التطبيق، عشان المتجر ما يضل بدون مدير.
        if (!AuthService.instance.isAdmin) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: () =>
                openScreen<void>(context, const DeleteAccountScreen()),
            child: Text(context.tr('delete_account')),
          ),
        ],
      ],
    );
  }

  Widget _buildChoices(String labelKey, List<Widget> choices) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr(labelKey), style: context.text.label),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: choices),
      ],
    );
  }

  Widget _buildItem(IconData icon, String labelKey, VoidCallback onTap) {
    final c = context.colors;
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: c.ink),
          title: Text(context.tr(labelKey), style: context.text.item),
          // السهم بينقلب لحاله بالعربي.
          trailing: Icon(Icons.chevron_right, color: c.muted),
          onTap: onTap,
        ),
        Divider(height: 1, color: c.line),
      ],
    );
  }
}

// دائرة فيها أول حرف من الاسم.
class InitialAvatar extends StatelessWidget {
  const InitialAvatar({super.key, required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final letter = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: context.colors.blush,
      child: Text(
        letter,
        style: context.text.h1.copyWith(
          fontSize: size * 0.45,
          color: context.colors.accent,
        ),
      ),
    );
  }
}
