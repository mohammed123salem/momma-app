import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

// على الجوال: المكتبة صغّرت الصورة لحالها، فبنقرأها بس.
// لقطات الشاشة (PNG) ممكن تضل كبيرة، فبنصغّر أبعادها لحد ما تناسب.
Future<Uint8List?> resizePhoto(String path, int maxBytes) async {
  final bytes = await File(path).readAsBytes();
  if (bytes.length <= maxBytes) return bytes;
  for (final width in [640, 480, 360]) {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: width);
    final image = (await codec.getNextFrame()).image;
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    codec.dispose();
    if (data != null && data.lengthInBytes <= maxBytes) {
      return data.buffer.asUint8List();
    }
  }
  return null;
}
