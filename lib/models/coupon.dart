import 'dart:math';

// كوبون خصم. المدير بيشوف كل الحقول، والزبون بيوصله من السيرفر
// الكود وقيمة الخصم وأقل مجموع بس.
class Coupon {
  const Coupon({
    required this.code,
    required this.isPercent,
    required this.value,
    this.minSubtotal = 0,
    this.maxUses,
    this.expires,
    this.active = true,
    this.used = 0,
  });

  factory Coupon.fromMap(
    String code,
    Map<String, dynamic> data, {
    DateTime? expires,
  }) =>
      Coupon(
        code: code,
        isPercent: data['type'] == 'percent',
        value: (data['value'] as num).toInt(),
        minSubtotal: (data['minSubtotal'] as num?)?.toInt() ?? 0,
        maxUses: (data['maxUses'] as num?)?.toInt(),
        used: (data['used'] as num?)?.toInt() ?? 0,
        active: data['active'] as bool? ?? true,
        expires: expires,
      );

  // حروف إنجليزية كبيرة وأرقام، من 3 لـ 20.
  static final codePattern = RegExp(r'^[A-Z0-9]{3,20}$');

  static String cleanCode(String text) => text.trim().toUpperCase();

  final String code;
  final bool isPercent;
  final int value; // نسبة أو دولار
  final int minSubtotal;
  final int? maxUses; // null: بدون حد
  final DateTime? expires; // null: ما بينتهي
  final bool active;
  final int used;

  bool isExpired(DateTime now) => expires?.isBefore(now) ?? false;
  bool get isFull => maxUses != null && used >= maxUses!;

  // نفس الحساب بالسيرفر (src/coupons.js)، والسيرفر هو اللي بيقرر.
  int discountFor(int subtotal) {
    if (subtotal < minSubtotal) return 0;
    final amount = isPercent ? (subtotal * value + 50) ~/ 100 : value;
    return min(amount, subtotal);
  }
}
