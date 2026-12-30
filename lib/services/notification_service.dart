import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../config.dart';
import 'app_exception.dart';
import 'auth_service.dart';
import 'local_storage.dart';
import 'settings_service.dart';

enum NotificationStatus {
  off,
  on,
  blocked, // المستخدم رفض، ولازم يغيّرها من إعدادات الجهاز
  unsupported, // زي Safari قبل ما ينضاف التطبيق للشاشة الرئيسية
}

// إشعارات الجهاز. التطبيق بس بيسجّل الجهاز، والسيرفر هو اللي بيبعت.
//
// كل جهاز إله token من Firebase، زي رقم تلفون للإشعارات.
// بنحفظه بـ devices/{token} مع صاحبه ولغته.
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  static const _key = 'notifications';

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  CollectionReference<Map<String, dynamic>> get _devices =>
      FirebaseFirestore.instance.collection('devices');

  bool get _wanted => LocalStorage.getText(_key) == 'on';

  Future<NotificationStatus> status() async {
    try {
      if (!await _messaging.isSupported()) {
        return NotificationStatus.unsupported;
      }
      final settings = await _messaging.getNotificationSettings();
      switch (settings.authorizationStatus) {
        case AuthorizationStatus.denied:
          // أندرويد بيرجّع denied حتى لو لسا ما سألنا، فبنخلي المستخدم يجرّب.
          return kIsWeb ? NotificationStatus.blocked : NotificationStatus.off;
        case AuthorizationStatus.notDetermined:
          return NotificationStatus.off;
        case AuthorizationStatus.authorized:
        case AuthorizationStatus.provisional:
          return _wanted ? NotificationStatus.on : NotificationStatus.off;
      }
    } catch (e) {
      debugPrint('Notifications are not available: $e');
      return NotificationStatus.unsupported;
    }
  }

  // لازم تنندى من ضغطة زر مباشرة، لأن الآيفون بيرفض طلب الإذن غير هيك.
  Future<NotificationStatus> turnOn() async {
    try {
      final settings = await _messaging.requestPermission();
      final status = settings.authorizationStatus;
      if (status == AuthorizationStatus.denied) {
        return NotificationStatus.blocked;
      }
      if (status == AuthorizationStatus.notDetermined) {
        return NotificationStatus.off; // سكّر السؤال بدون ما يجاوب
      }
      await _register();
      await LocalStorage.setText(_key, 'on');
      return NotificationStatus.on;
    } catch (e) {
      debugPrint('Notifications failed: $e');
      throw const AppException('err_notifications');
    }
  }

  Future<void> turnOff() async {
    await LocalStorage.setText(_key, 'off');
    await _unregister();
  }

  // مع كل فتحة للتطبيق: الـ token ممكن يتغير، أو اللغة، أو صاحب الحساب.
  Future<void> refresh() async {
    try {
      if (await status() == NotificationStatus.on) await _register();
    } catch (e) {
      debugPrint('Could not refresh notifications: $e');
    }
  }

  // عند تسجيل الخروج: عشان إشعارات هالحساب ما توصل لمستخدم ثاني.
  Future<void> signOut() async {
    if (_wanted) await _unregister();
  }

  Future<String?> _token() =>
      _messaging.getToken(vapidKey: kIsWeb ? vapidKey : null);

  Future<void> _register() async {
    final token = await _token();
    if (token == null) throw const AppException('err_notifications');
    await _devices.doc(token).set({
      'userId': AuthService.instance.uid,
      'lang': SettingsService.instance.language,
    }).timeout(const Duration(seconds: 20));
  }

  // بدون نت ما بنعلّق المستخدم: بنحاول كم ثانية وبنكمّل.
  Future<void> _unregister() async {
    try {
      final token = await _token().timeout(const Duration(seconds: 5));
      if (token == null) return;
      await _devices.doc(token).delete().timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('Could not remove this device: $e');
    }
  }
}
