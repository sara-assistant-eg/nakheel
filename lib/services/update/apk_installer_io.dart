import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

/// بينزّل الـ APK ويسلّمه لنظام أندرويد فيستدعي شاشة التثبيت.
///
/// **مش تثبيت صامت**: أندرويد بيعرض شاشة "تثبيت التطبيق؟" والمستخدم بيوافق.
/// لو حصل أي خطأ (نزول، صلاحية) بيرجع false عشان الشاشة تفتح الرابط في المتصفح.
class ApkInstaller {
  static const _channel = MethodChannel('nakheel/installer');

  static Future<String?> download(String url) async {
    final dir = Directory.systemTemp;
    final file = File('${dir.path}/nakheel-update.apk');
    final res = await http.get(Uri.parse(url)).timeout(const Duration(minutes: 3));
    if (res.statusCode != 200 || res.bodyBytes.isEmpty) return null;
    await file.writeAsBytes(res.bodyBytes, flush: true);
    return file.path;
  }

  static Future<bool> install(String path) async {
    try {
      final ok = await _channel.invokeMethod<bool>('installApk', {'path': path});
      return ok ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
