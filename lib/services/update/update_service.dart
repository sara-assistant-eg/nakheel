import 'dart:convert';

import 'package:http/http.dart' as http;

/// فحص تحديث بسيط: بيقرا version.json من الريبو ويقارن بالأرقام.
///
/// **مش تحديث تلقائي**: أندرويد مش بيسمح بتحديث صامت خارج Google Play.
/// اللي بيحصل: لو فيه نسخة أحدث، بيظهر بانر، والضغط عليه بيفتح صفحة
/// الـ Release عشان ينزّل الـ APK وينصّبه بنفسه.
class AppUpdate {
  const AppUpdate({required this.version, required this.notes, this.apkUrl});

  final String version;
  final String notes;
  final String? apkUrl;
}

class UpdateService {
  const UpdateService({this.versionUrl = defaultVersionUrl, this.client});

  final String versionUrl;
  final http.Client? client;

  /// قابل للتغيير وقت البناء:
  /// --dart-define=NAKHEEL_UPDATE_URL=https://...
  static const defaultVersionUrl = String.fromEnvironment(
    'NAKHEEL_UPDATE_URL',
    defaultValue: 'https://sara-assistant-eg.github.io/nakheel/version.json',
  );

  static const releasePage = String.fromEnvironment(
    'NAKHEEL_RELEASE_URL',
    defaultValue: 'https://sara-assistant-eg.github.io/nakheel/',
  );

  /// بيرجع null لو مفيش تحديث أو لو الفحص فشل — الفشل صامت عن المستخدم.
  Future<AppUpdate?> check(String currentVersion) async {
    try {
      final res = await (client ?? http.Client())
          .get(Uri.parse(versionUrl))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final latest = (body['version'] as String?)?.trim();
      if (latest == null || latest.isEmpty) return null;
      if (!_isNewer(latest, currentVersion)) return null;
      final apk = (body['apk'] as String?)?.trim();
      return AppUpdate(
        version: latest,
        notes: (body['notes'] as String?) ?? '',
        apkUrl: (apk == null || apk.isEmpty)
            ? null
            : (apk.startsWith('http') ? apk : 'https://sara-assistant-eg.github.io/nakheel/$apk'),
      );
    } catch (_) {
      return null;
    }
  }

  static bool _isNewer(String candidate, String current) {
    final a = candidate
        .split('.')
        .map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    final b = current
        .split('.')
        .map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    for (var i = 0; i < 3; i++) {
      final x = i < a.length ? a[i] : 0;
      final y = i < b.length ? b[i] : 0;
      if (x != y) return x > y;
    }
    return false;
  }
}
