import 'dart:ui';

import 'package:flutter/material.dart' show ThemeMode;

import 'local_storage.dart';

// إعدادات التطبيق: اللغة، المظهر، وهل المستخدم شاف شاشات الترحيب.
class SettingsService {
  SettingsService._();
  static final instance = SettingsService._();

  ThemeMode themeMode = ThemeMode.system;
  String language = 'en';
  bool onboardingSeen = false;

  void load() {
    final theme = LocalStorage.getText('theme');
    themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == theme,
      orElse: () => ThemeMode.system,
    );
    // أول مرة بناخد لغة الجهاز.
    final device = PlatformDispatcher.instance.locale.languageCode;
    language =
        LocalStorage.getText('language') ?? (device == 'ar' ? 'ar' : 'en');
    onboardingSeen = LocalStorage.getText('onboarding') == 'seen';
  }

  Future<void> setThemeMode(ThemeMode mode) {
    themeMode = mode;
    return LocalStorage.setText('theme', mode.name);
  }

  Future<void> setLanguage(String code) {
    language = code;
    return LocalStorage.setText('language', code);
  }

  Future<void> finishOnboarding() {
    onboardingSeen = true;
    return LocalStorage.setText('onboarding', 'seen');
  }
}
