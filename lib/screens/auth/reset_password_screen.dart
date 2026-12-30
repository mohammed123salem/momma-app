import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../services/app_exception.dart';
import '../../services/auth_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import 'auth_layout.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.sendPasswordReset(_email.text);
      if (!mounted) return;
      showMessage(context, context.tr('link_sent'));
      Navigator.pop(context);
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMessage(context, context.tr(e.messageKey));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: context.tr('reset_title'),
      subtitle: context.tr('reset_text'),
      children: [
        Form(
          key: _formKey,
          child: AppTextField(
            label: context.tr('email'),
            hint: 'you@example.com',
            controller: _email,
            validator: (value) => checkEmail(context, value),
            keyboardType: TextInputType.emailAddress,
            autofill: AutofillHints.email,
            isLast: true,
            onSubmit: _send,
          ),
        ),
        AppButton(
          label: context.tr('send_link'),
          loading: _loading,
          onPressed: _send,
        ),
      ],
    );
  }
}
