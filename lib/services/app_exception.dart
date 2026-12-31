import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';

import 'error_reporter.dart';

// خطأ موحّد لكل التطبيق. بيحمل مفتاح ترجمة، والشاشة بتعرضه بلغة المستخدم.
class AppException implements Exception {
  const AppException(this.messageKey);
  final String messageKey;
}

// بتحوّل رموز أخطاء Firebase لمفاتيح ترجمة مفهومة.
AppException toAppException(Object error) {
  if (error is AppException) return error;
  if (error is TimeoutException) return const AppException('network_error');
  if (error is DioException) return _fromApi(error);
  if (error is! FirebaseException) return const AppException('err_unknown');

  switch (error.code) {
    // ما بنحكي "الإيميل غير موجود"، عشان ما حدا يعرف مين مسجل عنا.
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return const AppException('err_login');
    case 'invalid-email':
      return const AppException('err_email');
    case 'email-already-in-use':
    case 'account-exists-with-different-credential':
      return const AppException('err_email_used');
    case 'weak-password':
      return const AppException('err_weak');
    case 'too-many-requests':
      return const AppException('err_many');
    case 'user-disabled':
      return const AppException('err_disabled');
    case 'permission-denied':
      return const AppException('err_permission');
    case 'network-request-failed':
    case 'unavailable':
    case 'deadline-exceeded':
      return const AppException('network_error');
    default:
      return const AppException('err_unknown');
  }
}

// أخطاء الـ API: السيرفر بيبعت رمز، وبنحوّله لمفتاح ترجمة.
AppException _fromApi(DioException error) {
  // ممكن الخطأ يكون من Firebase وقت جلب التوكن.
  final cause = error.error;
  if (cause is FirebaseException) return toAppException(cause);

  final data = error.response?.data;
  // ما في رد: السيرفر طافي أو النت مقطوع.
  if (data == null) return const AppException('network_error');

  final details = data is Map ? data['error'] : null;
  final code = details is Map ? details['code'] : null;
  return AppException(
    const {
          'price_changed': 'err_price',
          'product_gone': 'err_gone',
          'invalid_size': 'err_gone',
          'out_of_stock': 'err_stock',
          'choose_zone': 'err_zone',
          'coupon_invalid': 'err_coupon',
          'coupon_min': 'err_coupon',
          'coupon_used': 'err_coupon_used',
          'forbidden': 'err_permission',
          'not_cancellable': 'err_cancel',
          'order_on_the_way': 'err_on_the_way',
          'admin_account': 'err_admin_account',
          'too_many_requests': 'err_many',
          'unauthenticated': 'err_permission',
          'email_not_verified': 'err_permission',
        }[code] ??
        'err_unknown',
  );
}

// بتشغّل العملية، وأي خطأ بيطلع منها بيصير AppException.
Future<T> guard<T>(Future<T> Function() action) async {
  try {
    return await action();
  } catch (error, stack) {
    // المستخدم بيشوف رسالة، والمدير بيوصله تقرير إذا الخطأ مش متوقع.
    ErrorReporter.instance.report(error, stack);
    throw toAppException(error);
  }
}
