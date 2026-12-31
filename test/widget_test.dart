import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momma_app/config.dart';
import 'package:momma_app/data/mock_products.dart';
import 'package:momma_app/data/privacy_policy.dart';
import 'package:momma_app/l10n/strings.dart';
import 'package:momma_app/models/coupon.dart';
import 'package:momma_app/models/delivery.dart';
import 'package:momma_app/models/models.dart';
import 'package:momma_app/screens/orders/order_timeline.dart';
import 'package:momma_app/services/app_exception.dart';
import 'package:momma_app/services/error_reporter.dart';
import 'package:momma_app/theme/app_theme.dart';
import 'package:momma_app/utils/helpers.dart';
import 'package:momma_app/utils/product_search.dart';

// شغّل الفحوصات بالأمر: flutter test
// هدول ما بيحتاجوا Firebase، لأن المنطق المهم معزول عنه.
void main() {
  test('every text has English and Arabic', () {
    strings.forEach((key, pair) {
      expect(pair.length, 2, reason: key);
      expect(pair.every((text) => text.isNotEmpty), isTrue, reason: key);
    });
  });

  test('search in both languages, price filter and sort', () {
    List<String> ids(ProductFilter filter) =>
        searchProducts(mockProducts, filter).map((p) => p.id).toList();
    expect(ids(const ProductFilter(query: 'dress')).length, 2);
    expect(ids(const ProductFilter(query: 'فساتين')).length, 2);
    expect(ids(const ProductFilter(query: 'احذيه')), ['court_sneakers']);
    expect(
      ids(const ProductFilter(maxPrice: 30, sort: SortBy.priceLow)),
      ['tassel_scarf', 'canvas_tote', 'stitch_tee'],
    );
  });

  test('an order keeps the price paid', () {
    final item = CartItem(product: mockProducts[0], size: 'M', quantity: 2);
    final copy = CartItem.fromOrderMap(item.toOrderMap());
    expect(copy.total, 128);
    expect(copy.product.nameAr, mockProducts[0].nameAr);
  });

  test('every error has a message', () {
    expect(strings.containsKey(toAppException('x').messageKey), isTrue);
  });

  test('stock: limits, sold out, and no limit', () {
    Product product(Map<String, int> stock) => Product.fromMap(
          'x',
          {...mockProducts[0].toMap(), 'sizes': ['S', 'M'], 'stock': stock},
        );
    final some = product({'S': 0, 'M': 3});
    expect(some.isAvailable('S'), isFalse);
    expect(some.maxFor('M'), 3);
    expect(some.soldOut, isFalse);
    expect(product({'S': 0, 'M': 0}).soldOut, isTrue);
    expect(product({}).maxFor('S'), maxPerItem);
    expect(CartItem(product: some, size: 'M', quantity: 4).inStock, isFalse);
  });

  test('saving a product keeps items sold in the meantime', () {
    // المدير شاف 5 و 5، وغيّر L بس. وبهالوقت انباعت قطعتين من M.
    expect(
      mergeStock(
        sizes: ['M', 'L', 'XL'],
        before: {'M': 5, 'L': 5, 'S': 1},
        after: {'M': 5, 'L': 9},
        now: {'M': 3, 'L': 5, 'S': 1},
      ),
      {'M': 3, 'L': 9},
    );
  });

  test('delivery fee depends on the area and the amount', () {
    const gaza = DeliveryZone(id: 'g', name: 'Gaza', nameAr: 'غزة', fee: 3);
    const settings = DeliverySettings(zones: [gaza], freeOver: 100);
    expect(settings.feeFor(null, 50), isNull); // لازم يختار منطقته
    expect(settings.feeFor(gaza, 99), 3);
    expect(settings.feeFor(gaza, 100), 0);
    expect(settings.leftForFree(80), 20);
    expect(settings.leftForFree(100), isNull);
    expect(const DeliverySettings().feeFor(null, 500), 5);
    // الحفظ والقراءة بيرجّعوا نفس الإشي.
    final copy = DeliverySettings.fromMap(settings.toMap());
    expect(copy.toMap(), settings.toMap());
    expect(copy.zone('g')?.nameAr, 'غزة');
  });

  test('coupon discounts match the server', () {
    const percent = Coupon(
      code: 'SAVE10',
      isPercent: true,
      value: 10,
      minSubtotal: 100,
    );
    expect(percent.discountFor(99), 0); // أقل من الحد
    expect(percent.discountFor(120), 12);
    expect(percent.discountFor(125), 13); // 12.5 بتتقرّب لفوق
    const amount = Coupon(code: 'BIG', isPercent: false, value: 200);
    expect(amount.discountFor(120), 120); // ما بيزيد عن السعر
    expect(Coupon.cleanCode(' momma10 '), 'MOMMA10');
    expect(Coupon.codePattern.hasMatch('خصم'), isFalse);
  });

  test('only unexpected errors are reported', () {
    expect(ErrorReporter.shouldReport(StateError('bug')), isTrue);
    expect(ErrorReporter.shouldReport(TimeoutException('slow')), isFalse);
    expect(ErrorReporter.shouldReport(const AppException('err_login')), isFalse);

    DioException api(int? status) {
      final request = RequestOptions(path: '/orders/abc/cancel');
      return DioException(
        requestOptions: request,
        response: status == null
            ? null
            : Response(
                requestOptions: request,
                statusCode: status,
                data: {
                  'error': {'code': 'invalid_request'},
                },
              ),
      );
    }

    expect(ErrorReporter.shouldReport(api(null)), isFalse); // بدون نت
    expect(ErrorReporter.shouldReport(api(500)), isFalse); // السيرفر سجّله
    expect(ErrorReporter.shouldReport(api(400)), isTrue);
    expect(ErrorReporter.describe(api(400)), 'API 400 /orders');
  });

  test('the version is the same everywhere', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: $appVersion+'));
  });

  test('numbers typed on an Arabic keyboard', () {
    expect(readNumber(' ٢٠٥ '), 205);
    expect(readNumber('12'), 12);
    expect(readNumber(''), isNull);
  });

  test('the privacy page on the website matches the app', () {
    final page = File('web/privacy.html')
        .readAsStringSync()
        .replaceAll(RegExp('<a href="mailto:[^>]*>|</a>'), '');
    for (final section in privacyPolicy) {
      for (final text in [...section.title, ...section.body]) {
        for (final line in text.split('\n')) {
          expect(page, contains('>$line<'));
        }
      }
    }
  });

  testWidgets('order timeline shows three steps', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppColors.light, Brightness.light),
        home: const Scaffold(
          body: OrderTimeline(status: OrderStatus.onTheWay),
        ),
      ),
    );
    expect(find.text('Preparing'), findsOneWidget);
    expect(find.text('On the way'), findsOneWidget);
    expect(find.text('Delivered'), findsOneWidget);
  });
}
