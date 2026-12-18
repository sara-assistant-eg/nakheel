import 'dart:io';
import 'dart:typed_data';

/// بيقرا الصورة من مسار على الجهاز.
Future<Uint8List?> readBytesAt(String path) async {
  try {
    final file = File(path);
    if (!await file.exists()) return null;
    return await file.readAsBytes();
  } catch (_) {
    return null;
  }
}
