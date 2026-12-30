import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'app_exception.dart';
// ملف الجوال، أو ملف الويب إذا التطبيق بيشتغل بالمتصفح.
import 'photo_resize_io.dart'
    if (dart.library.js_interop) 'photo_resize_web.dart';

// صور المنتجات اللي بيضيفها المدير.
//
// بنحفظها بـ Firestore، كل صورة بمستند لحالها، فما بنحتاج خدمة تخزين مدفوعة.
// بالمنتج بنكتب رقم الصورة بس: imageUrl = 'db:رقمها'.
//
// الصورة ما بتتغير أبدًا بعد ما تنحفظ. تغيير صورة المنتج يعني صورة برقم جديد،
// فبنقدر نحتفظ فيها على الجهاز بدون خوف تصير قديمة.
class PhotoService {
  PhotoService._();
  static final instance = PhotoService._();

  static const prefix = 'db:';
  // مستند Firestore أقصى حجم له 1 ميجا، فبنترك مساحة احتياط.
  static const maxBytes = 900 * 1000;

  static bool isStored(String url) => url.startsWith(prefix);

  CollectionReference<Map<String, dynamic>> get photos =>
      FirebaseFirestore.instance.collection('photos');

  final Map<String, Uint8List> _ready = {};
  final Map<String, Future<Uint8List>> _loading = {};

  // الصورة إذا كانت محمّلة من قبل، وإلا null.
  Uint8List? cached(String url) => _ready[url];

  // نفس الصورة بتنطلب مرة وحدة، حتى لو ظهرت بأكثر من مكان.
  Future<Uint8List> load(String url) => _loading[url] ??= _download(url);

  Future<Uint8List> _download(String url) async {
    try {
      final doc = photos.doc(url.substring(prefix.length));
      final data = await _fromDevice(doc) ?? (await doc.get()).data();
      final blob = data?['bytes'];
      if (blob is! Blob) throw const AppException('err_photo');
      return _ready[url] = blob.bytes;
    } catch (_) {
      _loading.remove(url); // عشان نقدر نحاول مرة ثانية
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> _fromDevice(
    DocumentReference<Map<String, dynamic>> doc,
  ) async {
    try {
      return (await doc.get(const GetOptions(source: Source.cache))).data();
    } on FirebaseException {
      return null; // مش محفوظة على الجهاز
    }
  }

  // بتفتح معرض الصور. بترجع null إذا المستخدم سكّره بدون ما يختار.
  Future<Uint8List?> pick() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        // على الويب التصغير بـ photo_resize_web.dart.
        maxWidth: kIsWeb ? null : 900,
        maxHeight: kIsWeb ? null : 1200,
        imageQuality: kIsWeb ? null : 80,
      );
      if (file == null) return null;
      final bytes = await resizePhoto(file.path, maxBytes);
      if (bytes != null) return bytes;
    } catch (e) {
      debugPrint('Photo failed: $e');
    }
    throw const AppException('err_photo');
  }
}
