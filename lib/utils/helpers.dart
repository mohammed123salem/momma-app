import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/coupon.dart';

// \u200E علامة مخفية بتثبّت الاتجاه، فالدولار بيضل قبل الرقم جوا النص العربي.
String money(int amount) => '\u200E\$$amount';

// قيمة الكوبون: "10%" أو "$5".
String couponValue(Coupon coupon) =>
    coupon.isPercent ? '\u200E${coupon.value}%' : money(coupon.value);

// رقم من حقل نص، حتى لو مكتوب بالأرقام العربية. بترجع null إذا فاضي.
int? readNumber(String text) {
  final digits = text.trim().replaceAllMapped(
        RegExp('[٠-٩]'),
        (match) => '٠١٢٣٤٥٦٧٨٩'.indexOf(match[0]!).toString(),
      );
  return int.tryParse(digits);
}

// ---------- فحص الحقول ----------
// كل دالة بترجع نص الخطأ، أو null إذا القيمة صح.

String? checkEmail(BuildContext context, String? value) {
  final ok =
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((value ?? '').trim());
  return ok ? null : context.tr('err_email');
}

String? checkPassword(BuildContext context, String? value) =>
    (value ?? '').length >= 6 ? null : context.tr('err_password');

String? checkPrice(BuildContext context, String? value) =>
    (readNumber(value ?? '') ?? 0) > 0 ? null : context.tr('err_price_value');

// السيرفر بيقبل مقاس لحد 20 حرف.
String? checkSize(BuildContext context, String? value) {
  final size = (value ?? '').trim();
  return size.isNotEmpty && size.length <= 20
      ? null
      : context.tr('err_required');
}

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
