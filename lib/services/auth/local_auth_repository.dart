import 'dart:convert';

import 'auth_repository.dart';
import 'key_value_store.dart';
import 'password_hash.dart';

/// حساب محلي بالكامل على الجهاز — مفيش سيرفر في الديمو.
///
/// التخزين: مشفّر على مستوى النظام (Android Keystore) عبر flutter_secure_storage.
/// كلمة السر: PBKDF2-HMAC-SHA256 بـ 20000 دورة وملح عشوائي — مش نص صريح.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._store);

  final KeyValueStore _store;

  static const _usersKey = 'nakheel.users.v1';
  static const _sessionKey = 'nakheel.session.v1';

  @override
  Future<Account?> currentAccount() async {
    final email = await _store.read(_sessionKey);
    if (email == null || email.isEmpty) return null;
    final users = await _readUsers();
    final row = users[email];
    if (row == null) return null;
    return Account.fromJson(Map<String, dynamic>.from(row['account'] as Map));
  }

  @override
  Future<Account> signUp({
    required String name,
    required String email,
    required String phone,
    required String job,
    required String address,
    required String password,
  }) async {
    final normalized = _normalizeEmail(email);
    if (name.trim().isEmpty) throw const AuthFailure('الاسم مطلوب');
    if (!_looksLikeEmail(normalized)) throw const AuthFailure('البريد مش صحيح');
    if (_normalizePhone(phone).length < 10) throw const AuthFailure('رقم الواتساب مش صحيح');
    if (password.length < 6) throw const AuthFailure('كلمة السر 6 حروف على الأقل');

    final users = await _readUsers();
    if (users.containsKey(normalized)) {
      throw const AuthFailure('فيه حساب بالبريد ده — سجّل دخول');
    }

    final account = Account(
      email: normalized,
      name: name.trim(),
      phone: _normalizePhone(phone),
      job: job.trim(),
      address: address.trim(),
      createdAt: DateTime.now(),
    );

    users[normalized] = {
      'account': account.toJson(),
      'password': PasswordHash.create(password),
    };
    await _writeUsers(users);
    await _store.write(_sessionKey, normalized);
    return account;
  }

  @override
  Future<Account> signIn({required String email, required String password}) async {
    final normalized = _normalizeEmail(email);
    final users = await _readUsers();
    final row = users[normalized];
    if (row == null) throw const AuthFailure('مفيش حساب بالبريد ده');
    final stored = row['password'] as String?;
    if (stored == null || !PasswordHash.verify(password, stored)) {
      throw const AuthFailure('كلمة السر غلط');
    }
    await _store.write(_sessionKey, normalized);
    return Account.fromJson(Map<String, dynamic>.from(row['account'] as Map));
  }

  @override
  Future<void> signOut() => _store.delete(_sessionKey);

  Future<Map<String, dynamic>> _readUsers() async {
    final raw = await _store.read(_usersKey);
    if (raw == null || raw.isEmpty) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<void> _writeUsers(Map<String, dynamic> users) =>
      _store.write(_usersKey, jsonEncode(users));

  static String _normalizeEmail(String e) => e.trim().toLowerCase();

  static String _normalizePhone(String p) {
    final digits = p.replaceAll(RegExp(r'[^0-9+]'), '');
    return digits.startsWith('+') ? digits : digits;
  }

  static bool _looksLikeEmail(String e) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e);
}
