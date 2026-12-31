// إعدادات التوصيل اللي بيحددها المدير. محفوظة بـ settings/delivery.
//
// نفس الحساب موجود بالسيرفر (src/delivery.js)، والسيرفر هو اللي بيقرر السعر.
// هون بنحسبه بس عشان نعرضه للزبون قبل ما يطلب.
class DeliveryZone {
  const DeliveryZone({
    required this.id,
    required this.name,
    required this.nameAr,
    this.fee = 0,
  });

  factory DeliveryZone.fromMap(Map<String, dynamic> data) => DeliveryZone(
        id: data['id'] as String,
        name: data['name'] as String,
        nameAr: data['nameAr'] as String,
        fee: (data['fee'] as num?)?.toInt() ?? 0,
      );

  final String id;
  final String name;
  final String nameAr;
  final int fee;

  Map<String, dynamic> toMap() =>
      {'id': id, 'name': name, 'nameAr': nameAr, 'fee': fee};
}

class DeliverySettings {
  const DeliverySettings({this.zones = const [], this.freeOver});

  factory DeliverySettings.fromMap(Map<String, dynamic> data) =>
      DeliverySettings(
        zones: [
          for (final zone in data['zones'] as List? ?? const [])
            DeliveryZone.fromMap(Map<String, dynamic>.from(zone as Map)),
        ],
        freeOver: (data['freeOver'] as num?)?.toInt(),
      );

  static const defaultFee = 5; // إذا المدير لسا ما أضاف مناطق

  final List<DeliveryZone> zones;
  final int? freeOver; // null: التوصيل المجاني مش مفعّل

  DeliveryZone? zone(String? id) =>
      zones.where((zone) => zone.id == id).firstOrNull;

  // null: لازم الزبون يختار منطقته أول.
  int? feeFor(DeliveryZone? zone, int subtotal) {
    if (zones.isNotEmpty && zone == null) return null;
    if (freeOver case final limit? when subtotal >= limit) return 0;
    return zone?.fee ?? defaultFee;
  }

  // كم ضايل ليصير التوصيل مجاني، أو null إذا صار أو مش مفعّل.
  int? leftForFree(int subtotal) {
    final limit = freeOver;
    return limit == null || subtotal >= limit ? null : limit - subtotal;
  }

  Map<String, dynamic> toMap() => {
        'zones': [for (final zone in zones) zone.toMap()],
        'freeOver': freeOver,
      };
}
