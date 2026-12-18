import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// على الويب مفيش ملفات على القرص: مسار الصورة اللي راجع من image_picker
/// هو blob: URL، فبنقراه بطلب HTTP عادي.
Future<Uint8List?> readBytesAt(String path) async {
  try {
    final res = await http.get(Uri.parse(path)).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200 || res.bodyBytes.isEmpty) return null;
    return res.bodyBytes;
  } catch (_) {
    return null;
  }
}
