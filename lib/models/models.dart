import 'dart:math';

import 'delivery.dart';

// الموديلات: شكل البيانات اللي بيتعامل معها التطبيق.
//
// toMap بتحوّل الكائن لـ Map عشان نحفظه بـ Firestore، و fromMap بترجّعه كائن.
// الملف ما بيعرف إشي عن Firebase، وهيك بنقدر نفحصه لحاله.

const oneSize = 'one';

// أكثر كمية من نفس القطعة بالطلب الواحد.
const maxPerItem = 9;

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.category,
    required this.price,
    required this.description,
    required this.descriptionAr,
    this.sizes = const ['S', 'M', 'L', 'XL'],
    this.imageUrl = '',
    this.stock = const {},
  });

  // ?? قيمة احتياطية إذا الحقل ناقص بقاعدة البيانات.
  factory Product.fromMap(String id, Map<String, dynamic> data) => Product(
        id: id,
        name: data['name'] as String? ?? '',
        nameAr: data['nameAr'] as String? ?? data['name'] as String? ?? '',
        category: data['category'] as String? ?? '',
        price: (data['price'] as num? ?? 0).toInt(),
        description: data['description'] as String? ?? '',
        descriptionAr: data['descriptionAr'] as String? ?? '',
        sizes: List<String>.from(data['sizes'] as List? ?? const [oneSize]),
        imageUrl: data['imageUrl'] as String? ?? '',
        stock: {
          for (final entry in (data['stock'] as Map? ?? const {}).entries)
            entry.key as String: (entry.value as num).toInt(),
        },
      );

  final String id;
  final String name;
  final String nameAr;
  final String category;
  final int price; // بالدولار
  final String description;
  final String descriptionAr;
  final List<String> sizes;

  // رابط من النت، أو 'db:رقم' لصورة رفعها المدير، وإذا فاضي بناخدها من assets.
  final String imageUrl;

  // كم قطعة ضايلة من كل مقاس. المقاس اللي مش مكتوب هون ما إله حد.
  final Map<String, int> stock;

  bool isAvailable(String size) => (stock[size] ?? 1) > 0;
  bool get soldOut => !sizes.any(isAvailable);

  // أكثر كمية بيقدر الزبون يطلبها من هالمقاس.
  int maxFor(String size) => min(stock[size] ?? maxPerItem, maxPerItem);

  // اسم الصورة هو نفسه رقم المنتج.
  String get image => 'assets/images/$id.png';

  Map<String, dynamic> toMap() => {
        'name': name,
        'nameAr': nameAr,
        'category': category,
        'price': price,
        'description': description,
        'descriptionAr': descriptionAr,
        'sizes': sizes,
        'imageUrl': imageUrl,
        'stock': stock,
      };
}

// المخزون بعد ما المدير يحفظ التعديل.
//
// before: اللي شافه المدير لما فتح الشاشة، after: اللي كتبه، now: الموجود هلأ.
// ممكن زبون اشترى قطعة والمدير لسا بيعدّل، فالمقاس اللي ما غيّره المدير
// بيضل على رقمه الحالي، بدل ما نرجّعه للرقم القديم.
Map<String, int> mergeStock({
  required List<String> sizes,
  required Map<String, int> before,
  required Map<String, int> after,
  required Map<String, int> now,
}) {
  final result = <String, int>{};
  for (final size in sizes) {
    final value = after[size] == before[size] ? now[size] : after[size];
    if (value != null) result[size] = value;
  }
  return result;
}

class CartItem {
  CartItem({required this.product, required this.size, this.quantity = 1});

  final Product product;
  final String size;
  int quantity;

  int get total => product.price * quantity;

  // false إذا الكمية المطلوبة أكثر من الموجود.
  bool get inStock => quantity <= product.maxFor(size);

  // مفتاح مميز: نفس المنتج بمقاسين مختلفين هو سطرين.
  String get key => '${product.id}-$size';

  // للسلة: رقم المنتج بيكفي، لأن السعر لازم يكون دايمًا الحالي.
  Map<String, dynamic> toCartMap() =>
      {'product': product.id, 'size': size, 'quantity': quantity};

  // للطلب: بنحفظ الاسم والسعر وقت الشراء. لو تغير السعر بعدين، الطلب بيضل زي ما هو.
  Map<String, dynamic> toOrderMap() => {
        ...toCartMap(),
        'name': product.name,
        'nameAr': product.nameAr,
        'price': product.price,
        'imageUrl': product.imageUrl,
      };

  factory CartItem.fromOrderMap(Map<String, dynamic> data) => CartItem(
        product: Product.fromMap(data['product'] as String, data),
        size: data['size'] as String,
        quantity: (data['quantity'] as num).toInt(),
      );
}

// الترتيب مهم: شريط التتبع بيعتمد على index كل حالة.
enum OrderStatus { preparing, onTheWay, delivered, cancelled }

enum PaymentMethod { cash, card }

class ShopOrder {
  ShopOrder({
    required this.docId,
    required this.id,
    required this.date,
    required this.items,
    required this.shipping,
    required this.payment,
    required this.address,
    this.customer = '',
    this.phone = '',
    this.zone,
    this.coupon,
    this.discount = 0,
    this.status = OrderStatus.preparing,
    this.rating,
    this.review = '',
  });

  final String docId; // رقم المستند بـ Firestore
  final String id; // الرقم القصير اللي بيشوفه الزبون
  final DateTime date;
  final List<CartItem> items;
  final int shipping;
  final PaymentMethod payment;
  final String address;
  final String customer;
  final String phone;
  final DeliveryZone? zone; // null بالطلبات القديمة
  final String? coupon; // كود الخصم إذا استخدم واحد
  final int discount;
  final OrderStatus status;
  final int? rating; // null يعني لسا ما انعمل تقييم
  final String review;

  int get subtotal => items.fold(0, (total, item) => total + item.total);
  int get total => subtotal - discount + shipping;
  int get itemCount => items.fold(0, (total, item) => total + item.quantity);
}

class AppUser {
  AppUser({
    required this.name,
    required this.email,
    this.phone = '',
    this.address = '',
  });

  String name;
  final String email;
  String phone;
  String address;
}

enum SortBy { newest, priceLow, priceHigh }

// خيارات الفلترة بشاشة البحث.
class ProductFilter {
  const ProductFilter({
    this.query = '',
    this.category = 'All',
    this.maxPrice = highestPrice,
    this.sort = SortBy.newest,
  });

  static const highestPrice = 120;

  final String query;
  final String category;
  final int maxPrice;
  final SortBy sort;

  bool get isActive => maxPrice != highestPrice || sort != SortBy.newest;

  // نسخة جديدة مع تغيير قيمة أو أكثر.
  ProductFilter copyWith({
    String? query,
    String? category,
    int? maxPrice,
    SortBy? sort,
  }) {
    return ProductFilter(
      query: query ?? this.query,
      category: category ?? this.category,
      maxPrice: maxPrice ?? this.maxPrice,
      sort: sort ?? this.sort,
    );
  }
}
