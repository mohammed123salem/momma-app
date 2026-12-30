import 'dart:js_interop';
import 'dart:math';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

// على الويب: المتصفح نفسه بيفتح الصورة وبيصغّرها وبيحفظها JPEG.
// هيك بتزبط كل الصور اللي بيقدر يعرضها، زي صور الآيفون ولقطات الشاشة.
//
// path: رابط مؤقت (blob) للصورة اللي اختارها المستخدم.
Future<Uint8List?> resizePhoto(String path, int maxBytes) async {
  final image = web.HTMLImageElement()..src = path;
  await image.decode().toDart;

  final scale = [
    1.0, // ما بنكبّر الصور الصغيرة
    900 / image.naturalWidth,
    1200 / image.naturalHeight,
  ].reduce(min);
  final width = max(1, (image.naturalWidth * scale).round());
  final height = max(1, (image.naturalHeight * scale).round());

  final canvas = web.HTMLCanvasElement()
    ..width = width
    ..height = height;
  final paint = canvas.getContext('2d')! as web.CanvasRenderingContext2D;
  // JPEG ما فيه شفافية، فبدون خلفية بيصير الشفاف أسود.
  paint.fillStyle = '#ffffff'.toJS;
  paint.fillRect(0, 0, width, height);
  paint.drawImage(image, 0, 0, width, height);

  for (final quality in [0.8, 0.6, 0.4]) {
    // الشكل: "data:image/jpeg;base64,..."
    final url = canvas.toDataURL('image/jpeg', quality.toJS);
    final bytes = Uri.parse(url).data!.contentAsBytes();
    if (bytes.isNotEmpty && bytes.length <= maxBytes) return bytes;
  }
  return null;
}
