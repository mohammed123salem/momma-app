import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../data/mock_products.dart';
import '../models/coupon.dart';
import '../models/delivery.dart';
import '../models/error_report.dart';
import '../models/models.dart';
import '../utils/product_search.dart';
import 'api_client.dart';
import 'app_exception.dart';
import 'auth_service.dart';
import 'local_storage.dart';
import 'photo_service.dart';

// خدمة المتجر.
//
// المنتجات والطلبات بتمر من الـ API، لأنه لازم سيرفر يتأكد من الأسعار.
// المفضلة والسلة والتحديث المباشر من Firestore، لأنه أسرع فيهم.
//
// ترتيب البيانات:
//
//   products/{id}   المنتجات، الكل بيقرأها والمدير بس بيعدّلها
//   users/{uid}     بيانات المستخدم، ومعها المفضلة والسلة
//   photos/{id}     صور المنتجات اللي رفعها المدير
//   orders/{id}     الطلبات، وكل طلب فيه userId صاحبه
//   admins/{uid}    المدراء
//   settings/delivery  مناطق التوصيل وأسعارها
//   coupons/{code}  أكواد الخصم، المدير بس بيشوفها
//   errors/{id}     تقارير الأخطاء، السيرفر بيكتبها والمدير بيشوفها
class StoreService {
  StoreService._();
  static final instance = StoreService._();

  final _api = ApiClient.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection('products');
  CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection('orders');

  List<Product> products = [];
  final Set<String> favoriteIds = {};
  final List<CartItem> cart = [];
  DeliverySettings delivery = const DeliverySettings();
  Coupon? coupon; // الكود اللي طبّقه الزبون على السلة

  // ---------- التحميل ----------

  // userData: مستند المستخدم اللي جابته AuthService.
  Future<void> load(Map<String, dynamic> userData) => guard(() async {
        // مع بعض، عشان ما نستنى وحدة ورا الثانية.
        await Future.wait([
          _loadProducts().then((list) => products = list),
          _loadDelivery(),
        ]);

        favoriteIds
          ..clear()
          ..addAll(List<String>.from(userData['favorites'] as List? ?? []));

        coupon = null; // ممكن دخل مستخدم ثاني
        cart.clear();
        for (final item in userData['cart'] as List? ?? []) {
          final data = Map<String, dynamic>.from(item as Map);
          // إذا المنتج انحذف من المتجر بنتجاوزه.
          for (final p in products.where((p) => p.id == data['product'])) {
            cart.add(
              CartItem(
                product: p,
                size: data['size'] as String,
                quantity: (data['quantity'] as num).toInt(),
              ),
            );
          }
        }
      });

  // المنتجات من الـ API. وإذا السيرفر طافي بناخدها من Firestore مباشرة،
  // فالمتجر بيضل يفتح.
  Future<List<Product>> _loadProducts() async {
    try {
      final data = await _api.get('/products');
      return [
        for (final item in data['products'] as List)
          Product.fromMap(
            (item as Map<String, dynamic>)['id'] as String,
            item,
          ),
      ];
    } on DioException catch (e) {
      debugPrint('API is not reachable, using Firestore: ${e.type}');
    }

    final result = await _products.orderBy('order').get();
    // بدون نت Firestore بيرجّع النسخة المحفوظة على الجهاز.
    // إذا هي كمان فاضية، يعني ما قدرنا نجيب إشي.
    if (result.docs.isEmpty && result.metadata.isFromCache) {
      throw const AppException('network_error');
    }
    return [
      for (final doc in result.docs) Product.fromMap(doc.id, doc.data()),
    ];
  }

  Future<void> _loadDelivery() async {
    try {
      delivery = await _fetchDelivery() ?? const DeliverySettings();
    } on FirebaseException catch (e) {
      // المتجر بيضل يفتح. وإذا السعر طلع غلط، السيرفر بيرفض الطلب وبنحدّثه.
      debugPrint('Could not load delivery settings: ${e.code}');
    }
  }

  DocumentReference<Map<String, dynamic>> get _deliveryDoc =>
      _db.collection('settings').doc('delivery');

  Future<DeliverySettings?> _fetchDelivery([GetOptions? options]) async {
    final data = (await _deliveryDoc.get(options)).data();
    return data == null ? null : DeliverySettings.fromMap(data);
  }

  // حفظ المفضلة والسلة. ما بنستنى السيرفر، فالزر بيستجيب فورًا،
  // وبدون نت Firestore بيبعت التغيير لحاله لما يرجع الاتصال.
  void _saveUser(Map<String, dynamic> data) {
    unawaited(
      AuthService.instance.userDoc
          .set(data, SetOptions(merge: true))
          .catchError((Object e) => debugPrint('Save failed: $e')),
    );
  }

  void _saveCart() =>
      _saveUser({'cart': cart.map((item) => item.toCartMap()).toList()});

  // ---------- المنتجات ----------

  List<Product> find(ProductFilter filter) => searchProducts(products, filter);

  List<Product> related(Product product) {
    final others = products.where((p) => p.id != product.id);
    return [
      ...others.where((p) => p.category == product.category),
      ...others.where((p) => p.category != product.category),
    ].take(6).toList();
  }

  // ---------- المفضلة ----------

  bool isFavorite(Product p) => favoriteIds.contains(p.id);

  List<Product> get favorites => products.where(isFavorite).toList();

  void toggleFavorite(Product p) {
    // remove بترجع true إذا كان موجود وانحذف، وإلا بنضيفه.
    if (!favoriteIds.remove(p.id)) favoriteIds.add(p.id);
    _saveUser({'favorites': favoriteIds.toList()});
  }

  // ---------- السلة ----------

  int get cartCount => cart.fold(0, (total, item) => total + item.quantity);
  int get cartSubtotal => cart.fold(0, (total, item) => total + item.total);
  int get cartTotal =>
      cart.isEmpty ? 0 : cartSubtotal - discount + (shippingFee ?? 0);
  int get discount => coupon?.discountFor(cartSubtotal) ?? 0;
  // null: الزبون لسا ما اختار منطقته.
  int? get shippingFee => delivery.feeFor(zone, cartSubtotal);
  bool get cartInStock => cart.every((item) => item.inStock);

  void addToCart(Product product, String size, int quantity) {
    final same =
        cart.where((i) => i.product.id == product.id && i.size == size);
    if (same.isNotEmpty) {
      setQuantity(same.first, same.first.quantity + quantity);
      return;
    }
    cart.add(CartItem(product: product, size: size, quantity: quantity));
    _saveCart();
  }

  void setQuantity(CartItem item, int quantity) {
    // أقل إشي 1، حتى لو القطعة خلصت. الحذف إله زر لحاله.
    item.quantity = max(1, min(quantity, item.product.maxFor(item.size)));
    _saveCart();
  }

  void removeFromCart(CartItem item) {
    cart.remove(item);
    _saveCart();
  }

  // للتراجع عن الحذف: بنرجّع السطر لنفس مكانه.
  void restoreToCart(int index, CartItem item) {
    if (cart.any((i) => i.key == item.key)) return;
    cart.insert(index.clamp(0, cart.length).toInt(), item);
    _saveCart();
  }

  // ---------- منطقة التوصيل ----------

  // بنتذكرها على الجهاز، فالزبون بيختارها مرة وحدة بس.
  DeliveryZone? get zone => delivery.zone(LocalStorage.getText('zone'));

  Future<void> setZone(DeliveryZone zone) =>
      LocalStorage.setText('zone', zone.id);

  // ---------- كود الخصم ----------

  // السيرفر بيتأكد من الكود. وبيتأكد مرة ثانية وقت الطلب.
  Future<void> applyCoupon(String code) => guard(() async {
        final data = await _api.post('/coupons/check', {'code': code});
        coupon = Coupon.fromMap(code, data['coupon'] as Map<String, dynamic>);
      });

  // ---------- الطلبات ----------

  // Stream: Firestore بيبعت نسخة جديدة كل ما يتغير إشي،
  // فحالة الطلب بتتحدث قدام الزبون بدون ما يعمل تحديث.
  Stream<List<ShopOrder>> watchMyOrders() => _orders
      .where('userId', isEqualTo: AuthService.instance.uid)
      .snapshots()
      .map(
        (result) => result.docs.map(_readOrder).toList()
          ..sort((a, b) => b.date.compareTo(a.date)), // الأحدث أول
      );

  Stream<ShopOrder> watchOrder(String docId) => _orders
      .doc(docId)
      .snapshots()
      .where((doc) => doc.exists)
      .map(_readOrder);

  DeliveryZone? _readZone(Object? data) => data == null
      ? null
      : DeliveryZone.fromMap(Map<String, dynamic>.from(data as Map));

  ShopOrder _readOrder(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ShopOrder(
      docId: doc.id,
      id: data['number'] as String,
      // Timestamp هو نوع التاريخ بـ Firestore. بيكون null للحظات بعد الإنشاء.
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      items: [
        for (final item in data['items'] as List)
          CartItem.fromOrderMap(Map<String, dynamic>.from(item as Map)),
      ],
      shipping: (data['shipping'] as num).toInt(),
      payment: PaymentMethod.values.byName(data['payment'] as String),
      address: data['address'] as String,
      customer: data['customer'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      zone: _readZone(data['zone']),
      coupon: data['coupon'] as String?,
      discount: (data['discount'] as num?)?.toInt() ?? 0,
      status: OrderStatus.values.byName(data['status'] as String),
      rating: (data['rating'] as num?)?.toInt(),
      review: data['review'] as String? ?? '',
    );
  }

  // الطلب بينعمل بالسيرفر. إحنا بنبعت شو بدنا، وهو بيحسب السعر ويفضّي السلة.
  Future<ShopOrder> placeOrder({
    required PaymentMethod payment,
    required String address,
  }) =>
      guard(() async {
        final body = {
          'items': [
            for (final item in cart)
              {
                'productId': item.product.id,
                'size': item.size,
                'quantity': item.quantity,
              },
          ],
          'payment': payment.name,
          'address': address,
          if (zone case final zone?) 'zoneId': zone.id,
          // إذا السلة أقل من حد الكوبون، بنطلب بدونه وبيضل للمرة الجاي.
          if (discount > 0) 'coupon': coupon!.code,
          // مش السعر اللي بندفعه، بس السعر اللي شافه المستخدم.
          // إذا طلع مختلف عن حساب السيرفر، بيرفض الطلب.
          'expectedTotal': cartTotal,
        };

        // نفس الطلب بياخد نفس الرقم مع كل محاولة، فلو النت قطع
        // والمستخدم ضغط مرة ثانية، ما بينعمل طلبين.
        final content = jsonEncode(body);
        if (content != _lastContent) {
          _lastContent = content;
          _requestId = _orders.doc().id;
        }

        try {
          final data = await _api.post(
            '/orders',
            {...body, 'requestId': _requestId},
          );
          _lastContent = '';
          cart.clear();
          coupon = null;
          return _orderFromJson(data['order'] as Map<String, dynamic>);
        } on DioException catch (e) {
          final error = toAppException(e);
          // المتجر تغيّر من لما المستخدم فتحه: سعر أو كمية أو توصيل أو منتج انحذف.
          const outdated = {'err_price', 'err_stock', 'err_gone', 'err_zone'};
          if (outdated.contains(error.messageKey)) await _refreshCart();
          // الكود انتهى أو انستخدم بهالوقت، فبنشيله والمستخدم بيشوف السعر بدونه.
          const couponErrors = {'err_coupon', 'err_coupon_used'};
          if (couponErrors.contains(error.messageKey)) coupon = null;
          throw error;
        }
      });

  String _lastContent = '';
  String _requestId = '';

  ShopOrder _orderFromJson(Map<String, dynamic> data) => ShopOrder(
        docId: data['id'] as String,
        id: data['number'] as String,
        date: DateTime.parse(data['date'] as String).toLocal(),
        items: [
          for (final item in data['items'] as List)
            CartItem.fromOrderMap(item as Map<String, dynamic>),
        ],
        shipping: data['shipping'] as int,
        payment: PaymentMethod.values.byName(data['payment'] as String),
        address: data['address'] as String,
        zone: _readZone(data['zone']),
        coupon: data['coupon'] as String?,
        discount: data['discount'] as int? ?? 0,
        status: OrderStatus.values.byName(data['status'] as String),
      );

  // بنجيب الأسعار والكميات الجديدة وبنحطها بالسلة، عشان المستخدم يشوفها.
  // المنتج اللي انحذف من المتجر بينشال من السلة.
  Future<void> _refreshCart() async {
    products = await _loadProducts();
    await _loadDelivery();
    final fresh = {for (final p in products) p.id: p};
    final updated = [
      for (final item in cart)
        if (fresh[item.product.id] case final product?
            when product.sizes.contains(item.size))
          CartItem(product: product, size: item.size, quantity: item.quantity),
    ];
    cart
      ..clear()
      ..addAll(updated);
    _saveCart();
  }

  Future<void> cancelOrder(ShopOrder order) =>
      guard(() => _api.post('/orders/${order.docId}/cancel'));

  Future<void> rateOrder(ShopOrder order, int rating, String review) => guard(
        () => _api.post(
          '/orders/${order.docId}/rating',
          {'rating': rating, 'review': review.trim()},
        ),
      );

  // ---------- الإدارة ----------
  // قواعد Firestore بترفض هدول لأي حدا مش مدير.

  Stream<List<ShopOrder>> watchAllOrders() => _orders
      .orderBy('date', descending: true)
      .limit(100)
      .snapshots()
      .map((result) => result.docs.map(_readOrder).toList());

  Future<void> setOrderStatus(ShopOrder order, OrderStatus status) =>
      // من السيرفر، لأن الإلغاء بيرجّع القطع للمخزون.
      guard(
        () => _api.post('/orders/${order.docId}/status', {'status': status.name}),
      );

  // المنتجات للمدير، بتتحدّث لحالها مع كل طلب أو تعديل.
  Stream<List<Product>> watchProducts() =>
      _products.orderBy('order').snapshots().map(
            (result) => [
              for (final doc in result.docs)
                Product.fromMap(doc.id, doc.data()),
            ],
          );

  // إضافة منتج، أو تعديله إذا before مش null.
  // Transaction: يا بينحفظ كل إشي (الصورة والمنتج)، يا ولا إشي.
  Future<void> saveProduct(
    Product product, {
    Product? before,
    Uint8List? photo,
  }) =>
      guard(() async {
        // المنتج الجديد بيطلع أول واحد، فرقمه أصغر من أصغر رقم.
        var order = 0;
        if (before == null) {
          final first = await _products.orderBy('order').limit(1).get();
          if (first.docs.isNotEmpty) {
            order = (first.docs.first['order'] as num).toInt() - 1;
          }
        }
        final photoDoc = PhotoService.instance.photos.doc();
        final data = {
          ...product.toMap(),
          if (photo != null)
            'imageUrl': '${PhotoService.prefix}${photoDoc.id}',
        };

        await _db.runTransaction(
          (tx) async {
            if (before == null) {
              tx.set(_products.doc(), {...data, 'order': order});
            } else {
              final doc = _products.doc(before.id);
              final now = await tx.get(doc);
              if (!now.exists) throw const AppException('err_product_gone');
              tx.update(doc, {
                ...data,
                'stock': mergeStock(
                  sizes: product.sizes,
                  before: before.stock,
                  after: product.stock,
                  now: Product.fromMap(now.id, now.data()!).stock,
                ),
              });
            }
            if (photo != null) tx.set(photoDoc, {'bytes': Blob(photo)});
          },
          timeout: const Duration(seconds: 60), // الصورة ممكن تاخد وقت
        );
      });

  // الطلبات القديمة ما بتتأثر، لأن فيها نسخة من الاسم والسعر.
  // والصورة بنتركها، عشان تضل تظهر بهاي الطلبات.
  Future<void> deleteProduct(Product product) => guard(
        () => _db.runTransaction(
          (tx) async => tx.delete(_products.doc(product.id)),
        ),
      );

  // من السيرفر مباشرة، عشان المدير ما يعدّل على نسخة قديمة.
  // null: المدير لسا ما حفظ إعدادات.
  Future<DeliverySettings?> readDelivery() =>
      guard(() => _fetchDelivery(const GetOptions(source: Source.server)));

  Future<void> saveDelivery(DeliverySettings settings) => guard(() async {
        await _db.runTransaction(
          (tx) async => tx.set(_deliveryDoc, settings.toMap()),
        );
        delivery = settings;
      });

  CollectionReference<Map<String, dynamic>> get _coupons =>
      _db.collection('coupons');

  Stream<List<Coupon>> watchCoupons() => _coupons.snapshots().map(
        (result) => [
          for (final doc in result.docs)
            Coupon.fromMap(
              doc.id,
              doc.data(),
              expires: (doc.data()['expires'] as Timestamp?)?.toDate(),
            ),
        ],
      );

  Future<void> saveCoupon(Coupon coupon, {required bool isNew}) =>
      guard(() async {
        final doc = _coupons.doc(coupon.code);
        final expires = coupon.expires;
        final data = {
          'type': coupon.isPercent ? 'percent' : 'amount',
          'value': coupon.value,
          'minSubtotal': coupon.minSubtotal,
          'maxUses': coupon.maxUses,
          'expires': expires == null ? null : Timestamp.fromDate(expires),
          'active': coupon.active,
        };
        await _db.runTransaction((tx) async {
          final exists = (await tx.get(doc)).exists;
          if (isNew && exists) throw const AppException('err_coupon_exists');
          // used ما بنلمسه بالتعديل، لأن السيرفر بيزيده مع كل طلب.
          if (exists) {
            tx.update(doc, data);
          } else {
            tx.set(doc, {...data, 'used': 0});
          }
        });
      });

  Future<void> deleteCoupon(Coupon coupon) => guard(
        () => _db.runTransaction(
          (tx) async => tx.delete(_coupons.doc(coupon.code)),
        ),
      );

  CollectionReference<Map<String, dynamic>> get _errors =>
      _db.collection('errors');

  Stream<List<ErrorReport>> watchErrors() => _errors
      .orderBy('lastSeen', descending: true)
      .limit(50)
      .snapshots()
      .map((result) => result.docs.map(_readError).toList());

  ErrorReport _readError(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return ErrorReport(
      id: doc.id,
      message: data['message'] as String,
      stack: data['stack'] as String,
      where: data['where'] as String,
      platform: data['platform'] as String,
      version: data['version'] as String,
      count: (data['count'] as num).toInt(),
      lastSeen: (data['lastSeen'] as Timestamp).toDate(),
    );
  }

  Future<void> deleteError(ErrorReport error) => guard(
        () => _db.runTransaction(
          (tx) async => tx.delete(_errors.doc(error.id)),
        ),
      );

  String newId() => _products.doc().id;

  Future<void> uploadSampleProducts() => guard(() async {
        await _db.runTransaction((tx) async {
          for (var i = 0; i < mockProducts.length; i++) {
            final p = mockProducts[i];
            tx.set(_products.doc(p.id), {...p.toMap(), 'order': i});
          }
        });
      });
}
