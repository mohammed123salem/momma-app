import '../models/models.dart';

// البحث والفلترة. دالة عادية بدون Firebase، فبنقدر نفحصها بسهولة.

// كلمات عربية إضافية ممكن يكتبها الناس، حتى لو مش موجودة باسم المنتج.
const _arabicWords = {
  'linen_dress': 'فساتين',
  'wrap_dress': 'فساتين',
  'stitch_tee': 'قمصان تيشيرت تيشرت بلوزة',
  'oxford_shirt': 'قمصان',
  'cardigan': 'جاكيت جاكت سترات معاطف',
  'blazer': 'جاكيت جاكت بليزر سترات معاطف',
  'wide_trousers': 'بناطيل بنطلون',
  'straight_jeans': 'بناطيل بنطلون بنطال',
  'pleated_skirt': 'تنانير',
  'canvas_tote': 'شنطة شنط حقائب إكسسوارات',
  'court_sneakers': 'بوت كندرة أحذية إكسسوارات',
  'tassel_scarf': 'شال إكسسوارات',
};

// للمنتجات اللي بيضيفها المدير: كلمات حسب القسم.
const _categoryWords = {
  'Dresses': 'فستان فساتين',
  'Outerwear': 'معاطف سترات',
  'Accessories': 'إكسسوارات',
};

// بنوحّد الحروف المتشابهة، فـ "احذيه" بتلاقي "أحذية".
String _normalize(String text) => text
    .toLowerCase()
    .replaceAll(RegExp('[\u064B-\u0652\u0640]'), '') // التشكيل والتطويل
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي');

List<Product> searchProducts(List<Product> products, ProductFilter filter) {
  final words = _normalize(filter.query.trim()).split(RegExp(r'\s+'));
  final result = products.where((p) {
    final text = _normalize(
      '${p.name} ${p.category} ${p.nameAr} '
      '${_arabicWords[p.id] ?? ''} ${_categoryWords[p.category] ?? ''}',
    );
    final inCategory =
        filter.category == 'All' || p.category == filter.category;
    // أعلى قيمة بالشريط معناها "بدون حد".
    final inPrice = filter.maxPrice == ProductFilter.highestPrice ||
        p.price <= filter.maxPrice;
    return inCategory && inPrice && words.every(text.contains);
  }).toList();

  switch (filter.sort) {
    case SortBy.newest:
      break; // الترتيب الأصلي هو الأحدث
    case SortBy.priceLow:
      result.sort((a, b) => a.price.compareTo(b.price));
      break;
    case SortBy.priceHigh:
      result.sort((a, b) => b.price.compareTo(a.price));
      break;
  }
  return result;
}
