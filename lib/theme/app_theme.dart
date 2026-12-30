import 'package:flutter/material.dart';

// ألوان التطبيق بنسختين: فاتح وليلي.
//
// بنستخدم ThemeExtension بدل ألوان static، عشان لما يتغير الوضع
// كل ويدجت بتقرأ context.colors بتنرسم من جديد باللون الصح.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.soft,
    required this.line,
    required this.ink,
    required this.onInk,
    required this.muted,
    required this.primary,
    required this.accent,
    required this.blush,
  });

  final Color background; // خلفية الشاشة
  final Color surface; // البطاقات والأزرار العائمة
  final Color soft; // خلفية خفيفة
  final Color line; // الحدود والفواصل
  final Color ink; // النص الأساسي
  final Color onInk; // النص فوق لون ink
  final Color muted; // النص الثانوي
  final Color primary; // تعبئة الأزرار، والنص فوقها أبيض
  final Color accent; // نص وأيقونات بلون العلامة
  final Color blush;

  // ألوان الزخرفة ثابتة بالوضعين.
  static const brand = Color(0xFFA3123A);
  static const brandLight = Color(0xFFC23A5E);
  static const butter = Color(0xFFF2B632);

  static const light = AppColors(
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    soft: Color(0xFFF8F3F5),
    line: Color(0xFFE9E1E4),
    ink: Color(0xFF241A1E),
    onInk: Color(0xFFFFFFFF),
    muted: Color(0xFF6B5D63),
    primary: brand,
    accent: brand,
    blush: Color(0xFFF6D9DD),
  );

  static const dark = AppColors(
    background: Color(0xFF171114),
    surface: Color(0xFF231A1E),
    soft: Color(0xFF2A2025),
    line: Color(0xFF3D3036),
    ink: Color(0xFFF7F0F2),
    onInk: Color(0xFF171114),
    muted: Color(0xFFB9A9AF),
    primary: Color(0xFFBF2552),
    accent: Color(0xFFF292AC),
    blush: Color(0xFF4A2230),
  );

  @override
  AppColors copyWith() => this;

  // بتخلي الانتقال بين الفاتح والليلي ناعم بدل ما يقفز.
  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      soft: mix(soft, other.soft),
      line: mix(line, other.line),
      ink: mix(ink, other.ink),
      onInk: mix(onInk, other.onInk),
      muted: mix(muted, other.muted),
      primary: mix(primary, other.primary),
      accent: mix(accent, other.accent),
      blush: mix(blush, other.blush),
    );
  }
}

// أنماط النصوص. بتعتمد على الألوان واللغة.
class AppText {
  AppText(this._colors, this._isArabic);

  final AppColors _colors;
  final bool _isArabic;

  TextStyle _title(double size, [FontWeight weight = FontWeight.w700]) {
    return TextStyle(
      fontFamily: 'Bricolage',
      fontFamilyFallback: const ['Cairo'],
      fontSize: size,
      fontWeight: weight,
      color: _colors.ink,
      // الحروف العربية متصلة، فأي تباعد بيكسر شكلها.
      letterSpacing: _isArabic ? 0 : -0.5,
      height: _isArabic ? 1.4 : 1.15,
    );
  }

  TextStyle get display => _title(32);
  TextStyle get h1 => _title(28);
  TextStyle get title => _title(22);
  TextStyle get h2 => _title(19);

  // الشعار دايمًا بالإنجليزي.
  TextStyle logo(double size, {Color? color}) => TextStyle(
        fontFamily: 'Bricolage',
        fontSize: size,
        fontWeight: FontWeight.w800,
        letterSpacing: -size / 28,
        height: 1,
        color: color ?? _colors.accent,
      );

  TextStyle get body =>
      TextStyle(fontSize: 16, height: 1.5, color: _colors.muted);
  TextStyle get small => body.copyWith(fontSize: 14);
  TextStyle get label => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: _colors.ink,
      );
  TextStyle get item => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: _colors.ink,
      );
  TextStyle get price => TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: _colors.ink,
      );
}

// اختصارات: context.colors و context.text بدل Theme.of(context)...
extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  AppText get text => AppText(
        colors,
        Localizations.localeOf(this).languageCode == 'ar',
      );
}

const buttonTextStyle = TextStyle(
  fontFamily: 'Figtree',
  fontFamilyFallback: ['Cairo'],
  fontSize: 16,
  fontWeight: FontWeight.w700,
);

ThemeData buildAppTheme(AppColors c, Brightness brightness) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: 1.5),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'Figtree',
    fontFamilyFallback: const ['Cairo'],
    scaffoldBackgroundColor: c.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: brightness,
      primary: c.accent,
      surface: c.background,
      onSurface: c.ink,
    ),
    extensions: [c],
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: TextStyle(color: c.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      enabledBorder: border(c.line),
      focusedBorder: border(c.accent),
      errorBorder: border(c.accent),
      focusedErrorBorder: border(c.accent),
      errorStyle: TextStyle(color: c.accent, fontSize: 13),
      errorMaxLines: 2,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.background,
      surfaceTintColor: Colors.transparent,
      indicatorColor: c.blush,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: 'Figtree',
          fontFamilyFallback: const ['Cairo'],
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? c.accent : c.muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? c.accent : c.muted);
      }),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.ink,
      behavior: SnackBarBehavior.floating,
      actionTextColor: AppColors.butter,
      contentTextStyle: TextStyle(
        fontFamily: 'Figtree',
        fontFamilyFallback: const ['Cairo'],
        fontSize: 15,
        color: c.onInk,
      ),
    ),
  );
}
