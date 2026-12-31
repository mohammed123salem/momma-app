import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config.dart';
import 'app_exception.dart';

// تقارير الأخطاء: أي خطأ ما توقعناه بينبعت للسيرفر، والمدير بيشوفه بالتطبيق.
// ما بنبعت مين المستخدم، والسيرفر بيشيل أي إيميل أو رقم من النص.
class ErrorReporter {
  ErrorReporter._();
  static final instance = ErrorReporter._();

  // Dio لحاله بدون ApiClient: هداك بيحتاج Firebase، وممكن يكون هو اللي خربان.
  final _dio = Dio(
    BaseOptions(
      baseUrl: apiUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 90), // السيرفر ممكن يكون نايم
    ),
  );

  // خطأ بيتكرر مع كل رسم للشاشة ممكن يصير مئات المرات، فبنبعته مرة.
  static const _maxPerRun = 5;
  final _sent = <String>{};

  // بتلقط الأخطاء اللي ما في try/catch حواليها.
  void install() {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      // صورة ما نزلت بسبب النت مش خطأ بالتطبيق.
      if (details.silent || details.library == 'image resource service') return;
      report(
        details.exception,
        details.stack,
        where: details.context?.toDescription() ?? '',
      );
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      report(error, stack);
      return false; // خليه ينطبع كمان
    };
  }

  // من main: أخطاء الخلفية. وقت التطوير لازم نطبعها، وإلا بتضيع.
  void uncaught(Object error, StackTrace stack) {
    if (!kReleaseMode) debugPrint('$error\n$stack');
    report(error, stack);
  }

  void report(Object error, StackTrace? stack, {String where = ''}) {
    // وقت التطوير الخطأ ظاهر بالـ Terminal.
    if (!kReleaseMode || !shouldReport(error)) return;
    final message = describe(error);
    if (_sent.length >= _maxPerRun || !_sent.add(message)) return;
    unawaited(_sendQuietly(message, '${stack ?? ''}', where));
  }

  // المدير بيجرّب إن التقارير بتوصل.
  Future<void> sendTest() => guard(
        () => _send('Test report', '', 'admin'),
      );

  Future<void> _sendQuietly(String message, String stack, String where) async {
    try {
      await _send(message, stack, where);
    } catch (e) {
      // ما بنبلّغ عن فشل التبليغ، وإلا بندخل بدوامة.
      debugPrint('Could not send the report: $e');
    }
  }

  Future<void> _send(String message, String stack, String where) =>
      _dio.post<void>(
        '/errors',
        data: {
          'message': _cut(message, 500),
          'stack': _cut(stack, 4000),
          'where': _cut(where, 200),
          'platform': kIsWeb
              ? 'web (${defaultTargetPlatform.name})'
              : defaultTargetPlatform.name,
          'version': appVersion,
        },
      );

  static String _cut(String text, int max) =>
      text.substring(0, min(max, text.length));

  // النت المقطوع وكلمة السر الغلط مش أخطاء بالتطبيق، والمستخدم شاف رسالتها.
  static bool shouldReport(Object error) {
    if (error is AppException) return false; // انبلّغ عنه بمكانه إذا بلزم
    // أخطاء السيرفر الداخلية هو بيسجّلها بنفسه.
    if (error is DioException && (error.response?.statusCode ?? 0) >= 500) {
      return false;
    }
    final text = '$error';
    const offline = ['SocketException', 'ClientException', 'HandshakeException'];
    if (offline.any(text.startsWith)) return false;
    return toAppException(error).messageKey == 'err_unknown';
  }

  static String describe(Object error) {
    if (error is DioException) {
      // نص Dio طويل وفيه الرابط كامل، وهدول بيكفوا.
      final path = error.requestOptions.path.split('/').take(2).join('/');
      return 'API ${error.response?.statusCode} $path';
    }
    final text = '$error'.trim();
    return text.isEmpty ? '${error.runtimeType}' : text;
  }
}
