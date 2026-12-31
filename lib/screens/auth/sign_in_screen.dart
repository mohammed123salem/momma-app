import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../services/app_exception.dart';
import '../../services/auth_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import '../profile/privacy_screen.dart';
import 'after_sign_in.dart';
import 'auth_layout.dart';
import 'reset_password_screen.dart';
import 'sign_up_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // الإيميل و Google بيمشوا بنفس الخطوات، والفرق بس بعملية الدخول نفسها.
  // العملية بترجع false إذا المستخدم تراجع.
  Future<void> _run(Future<bool> Function() signIn) async {
    if (_loading) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      final done = await signIn();
      if (!mounted) return;
      if (done) {
        openAndClear(context, screenAfterSignIn());
      } else {
        setState(() => _loading = false);
      }
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMessage(context, context.tr(e.messageKey));
    }
  }

  void _signIn() {
    if (!_formKey.currentState!.validate()) return;
    _run(() async {
      await AuthService.instance.signIn(_email.text, _password.text);
      return true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: context.tr('welcome_back'),
      subtitle: context.tr('sign_in_text'),
      showBack: false,
      children: [
        // AutofillGroup بيربط الحقلين، فمدير كلمات السر بيعبّيهم مع بعض.
        AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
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
                  autofill: AutofillHints.password,
                  isLast: true,
                  onSubmit: _signIn,
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () =>
                openScreen<void>(context, const ResetPasswordScreen()),
            child: Text(context.tr('forgot_password')),
          ),
        ),
        const SizedBox(height: 10),
        AppButton(
          label: context.tr('sign_in'),
          loading: _loading,
          onPressed: _signIn,
        ),
        const SizedBox(height: 12),
        AppButton(
          label: context.tr('google'),
          outlined: true,
          onPressed: _loading
              ? null
              : () => _run(AuthService.instance.signInWithGoogle),
        ),
        const SizedBox(height: 20),
        AuthLink(
          text: context.tr('new_here'),
          action: context.tr('create_account'),
          onPressed: () => openScreen<void>(context, const SignUpScreen()),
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
