import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../config.dart';

// كل الحكي مع سيرفر الـ API بيمر من هون.
class ApiClient {
  ApiClient._() {
    // Interceptor: بيشتغل قبل كل طلب، فما بننسى التوكن بأي مكان.
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            // Firebase بيجدد التوكن لحاله لما تنتهي مدته.
            final token = await FirebaseAuth.instance.currentUser?.getIdToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            handler.next(options);
          } on FirebaseAuthException catch (e) {
            handler.reject(DioException(requestOptions: options, error: e));
          }
        },
      ),
    );
  }

  static final instance = ApiClient._();

  final _dio = Dio(
    BaseOptions(
      baseUrl: apiUrl,
      connectTimeout: const Duration(seconds: 15),
      // الاستضافة المجانية بتنام، وممكن تحتاج حوالي دقيقة لتصحى.
      receiveTimeout: const Duration(seconds: 90),
    ),
  );

  // بننادي السيرفر أول ما يفتح التطبيق، فبيكون صاحي لما المستخدم يوصل للدفع.
  Future<void> wakeUp() async {
    try {
      await _dio.get<Map<String, dynamic>>('/health');
    } on DioException catch (e) {
      debugPrint('API did not wake up: ${e.type}');
    }
  }

  // القراءة ما بتستنى كثير، لأن المنتجات إلها مصدر احتياطي (Firestore).
  Future<Map<String, dynamic>> get(String path) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      options: Options(receiveTimeout: const Duration(seconds: 6)),
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> post(
    String path, [
    Map<String, dynamic> body = const {},
  ]) async {
    final response = await _dio.post<Map<String, dynamic>>(path, data: body);
    return response.data!;
  }
}
