import 'package:shared_preferences/shared_preferences.dart';

import '../auth/key_value_store.dart';

/// نفس واجهة التخزين، لكن فوق SharedPreferences — للبيانات العادية
/// (طلبات، نخل، آخر فحص). الأسرار بتفضل في flutter_secure_storage.
class PrefsKeyValueStore implements KeyValueStore {
  PrefsKeyValueStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<PrefsKeyValueStore> open() async =>
      PrefsKeyValueStore(await SharedPreferences.getInstance());

  @override
  Future<String?> read(String key) async => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) async => _prefs.setString(key, value);

  @override
  Future<void> delete(String key) async => _prefs.remove(key);
}
