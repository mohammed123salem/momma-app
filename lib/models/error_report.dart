// تقرير خطأ مجمّع: نفس الخطأ من كل الأجهزة بمستند واحد.
class ErrorReport {
  const ErrorReport({
    required this.id,
    required this.message,
    required this.stack,
    required this.where,
    required this.platform,
    required this.version,
    required this.count,
    required this.lastSeen,
  });

  final String id;
  final String message;
  final String stack; // وين صار بالكود
  final String where; // شو كان التطبيق بيعمل
  final String platform;
  final String version; // فاضي إذا الخطأ من السيرفر
  final int count;
  final DateTime lastSeen;

  String get source => version.isEmpty ? platform : '$platform · $version';

  // النص اللي بينسخ، عشان ينبعت للمبرمج.
  String get details => [
        message,
        source,
        'Count: $count, last: ${lastSeen.toIso8601String()}',
        if (where.isNotEmpty) 'Where: $where',
        if (stack.isNotEmpty) stack,
      ].join('\n');
}
