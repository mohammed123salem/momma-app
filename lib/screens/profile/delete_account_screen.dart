import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../services/app_exception.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import '../auth/sign_in_screen.dart';

// بتشرح شو رح ينحذف قبل ما المستخدم يقرر.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  bool _loading = false;

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDialog(
        title: context.tr('delete_confirm'),
        message: context.tr(
          'delete_confirm_text',
          {'email': AuthService.instance.email},
        ),
        confirmLabel: context.tr('delete_account'),
        cancelLabel: context.tr('delete_keep'),
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.deleteAccount();
      if (!mounted) return;
      showMessage(context, context.tr('delete_done'));
      openAndClear(context, const SignInScreen());
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMessage(context, context.tr(e.messageKey));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_loading,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              PageHeader(title: context.tr('delete_account')),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  children: [
                    Text(context.tr('delete_intro'), style: context.text.body),
                    const SizedBox(height: 20),
                    _buildPoint(Icons.person_off_outlined, 'delete_point1'),
                    _buildPoint(Icons.cancel_outlined, 'delete_point2'),
                    _buildPoint(Icons.receipt_long_outlined, 'delete_point3'),
                  ],
                ),
              ),
              BottomPanel(
                children: [
                  AppButton(
                    label: context.tr('delete_account'),
                    loading: _loading,
                    onPressed: _delete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPoint(IconData icon, String key) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: context.colors.accent),
            const SizedBox(width: 14),
            Expanded(child: Text(context.tr(key), style: context.text.body)),
          ],
        ),
      );
}
