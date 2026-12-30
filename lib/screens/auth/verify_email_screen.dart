import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../services/app_exception.dart';
import '../../services/auth_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import '../main_shell.dart';
import 'auth_layout.dart';
import 'sign_in_screen.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

// WidgetsBindingObserver بيخبرنا لما المستخدم يطلع من التطبيق ويرجع.
class _VerifyEmailScreenState extends State<VerifyEmailScreen>
    with WidgetsBindingObserver {
  static const _waitSeconds = 60;

  Timer? _timer;
  int _wait = 0;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // رجع من تطبيق الإيميل: بنتأكد لحالنا بدون ما يضغط.
    if (state == AppLifecycleState.resumed) _check(silent: true);
  }

  Future<void> _check({bool silent = false}) async {
    if (_loading) return;
    setState(() => _loading = true);
    var message = 'verify_not_yet';
    try {
      final verified = await AuthService.instance.checkVerified();
      if (!mounted) return;
      if (verified) {
        openAndClear(context, const MainShell());
        return;
      }
    } on AppException catch (e) {
      message = e.messageKey;
    }
    if (!mounted) return;
    setState(() => _loading = false);
    if (!silent) showMessage(context, context.tr(message));
  }

  Future<void> _resend() async {
    _startWait();
    var message = 'verify_sent';
    try {
      await AuthService.instance.sendVerification();
    } on AppException catch (e) {
      message = e.messageKey;
    }
    if (mounted) showMessage(context, context.tr(message));
  }

  // عدّاد عشان ما ينبعت الإيميل كثير ورا بعض.
  void _startWait() {
    setState(() => _wait = _waitSeconds);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _wait--);
      if (_wait <= 0) timer.cancel();
    });
  }

  Future<void> _useOther() async {
    await AuthService.instance.signOut();
    if (mounted) openAndClear(context, const SignInScreen());
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: context.tr('verify_title'),
      subtitle: context.tr(
        'verify_text',
        {'email': AuthService.instance.email},
      ),
      showBack: false,
      children: [
        AppButton(
          label: context.tr('verify_done'),
          loading: _loading,
          onPressed: _check,
        ),
        const SizedBox(height: 12),
        AppButton(
          label: _wait > 0
              ? context.tr('verify_wait', {'n': _wait})
              : context.tr('verify_resend'),
          outlined: true,
          onPressed: _wait > 0 ? null : _resend,
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: _useOther,
          child: Text(context.tr('other_account')),
        ),
      ],
    );
  }
}
