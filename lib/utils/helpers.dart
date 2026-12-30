import 'package:flutter/material.dart';

import '../l10n/strings.dart';

// \u200E علامة مخفية بتثبّت الاتجاه، فالدولار بيضل قبل الرقم جوا النص العربي.
String money(int amount) => '\u200E\$$amount';

// ---------- فحص الحقول ----------
// كل دالة بترجع نص الخطأ، أو null إذا القيمة صح.

String? checkEmail(BuildContext context, String? value) {
  final ok =
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((value ?? '').trim());
  return ok ? null : context.tr('err_email');
}

String? checkPassword(BuildContext context, String? value) =>
    (value ?? '').length >= 6 ? null : context.tr('err_password');

String? checkRequired(BuildContext context, String? value) =>
    (value ?? '').trim().isNotEmpty ? null : context.tr('err_required');

// ---------- تنقل ورسائل ----------

Future<T?> openScreen<T>(BuildContext context, Widget screen) {
  return Navigator.push<T>(
    context,
    MaterialPageRoute<T>(builder: (_) => screen),
  );
}

// بتفتح شاشة وبتشيل كل اللي قبلها، زي بعد تسجيل الدخول.
void openAndClear(BuildContext context, Widget screen) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute<void>(builder: (_) => screen),
    (route) => false,
  );
}

void showMessage(
  BuildContext context,
  String text, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        duration: const Duration(seconds: 3),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ),
    );
}

// بعض الناس بيوقفوا الحركات من إعدادات الجهاز، فبنحترم اختيارهم.
bool reduceMotion(BuildContext context) =>
    MediaQuery.of(context).disableAnimations;
