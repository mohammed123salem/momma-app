import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../services/app_exception.dart';
import '../../services/auth_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import '../profile/privacy_screen.dart';
import 'after_sign_in.dart';
import 'auth_layout.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await AuthService.instance
          .signUp(_name.text, _email.text, _password.text);
      if (!mounted) return;
      openAndClear(context, screenAfterSignIn()); // شاشة تأكيد الإيميل
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMessage(context, context.tr(e.messageKey));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: context.tr('sign_up_title'),
      subtitle: context.tr('sign_up_text'),
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(
                label: context.tr('full_name'),
                hint: context.tr('name_hint'),
                controller: _name,
                validator: (value) => checkRequired(context, value),
                autofill: AutofillHints.name,
              ),
              AppTextField(
                label: context.tr('email'),
                hint: 'you@example.com',
                controller: _email,
                validator: (value) => checkEmail(context, value),
                keyboardType: TextInputType.emailAddress,
                autofill: AutofillHints.email,
              ),
              AppTextField(
                label: context.tr('password'),
                hint: context.tr('password_hint'),
                controller: _password,
                validator: (value) => checkPassword(context, value),
                isPassword: true,
                autofill: AutofillHints.newPassword,
              ),
              AppTextField(
                label: context.tr('confirm_password'),
                hint: context.tr('confirm_hint'),
                controller: _confirm,
                isPassword: true,
                isLast: true,
                onSubmit: _submit,
                validator: (value) =>
                    value == _password.text ? null : context.tr('err_match'),
              ),
            ],
          ),
        ),
        AppButton(
          label: context.tr('create_account'),
          loading: _loading,
          onPressed: _submit,
        ),
        const SizedBox(height: 20),
        AuthLink(
          text: context.tr('have_account'),
          action: context.tr('sign_in'),
          onPressed: () => Navigator.pop(context),
        ),
        AuthLink(
          text: context.tr('privacy_accept'),
          action: context.tr('privacy'),
          onPressed: () => openScreen<void>(context, const PrivacyScreen()),
        ),
      ],
    );
  }
}
