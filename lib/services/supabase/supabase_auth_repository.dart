import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_repository.dart';

/// حساب على Supabase: إيميل + باسورد، والبروفايل بيتعمل تلقائيًا بـ trigger
/// على auth.users (شوف supabase/schema.sql).
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  Account _account(User user) {
    final m = user.userMetadata ?? const <String, dynamic>{};
    return Account(
      email: user.email ?? '',
      name: (m['name'] ?? '') as String,
      phone: (m['phone'] ?? '') as String,
      job: (m['job'] ?? '') as String,
      address: (m['address'] ?? '') as String,
      createdAt: DateTime.tryParse(user.createdAt) ?? DateTime.now(),
    );
  }

  @override
  Future<Account?> currentAccount() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return _account(user);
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
    try {
      final res = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'name': name, 'phone': phone, 'job': job, 'address': address},
      );
      final user = res.user;
      if (user == null || res.session == null) {
        throw const AuthFailure('الحساب اتعمل بس محتاج تأكيد الإيميل قبل الدخول.');
      }
      return _account(user);
    } on AuthException catch (e) {
      throw AuthFailure(_message(e));
    }
  }

  @override
  Future<Account> signIn({required String email, required String password}) async {
    try {
      final res = await _client.auth.signInWithPassword(email: email.trim(), password: password);
      final user = res.user;
      if (user == null) throw const AuthFailure('مش قادر أدخل بالبيانات دي.');
      return _account(user);
    } on AuthException catch (e) {
      throw AuthFailure(_message(e));
    }
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  String _message(AuthException e) {
    // بنطابق على الرسالة والكود مع بعض، وبنرجّع سبب حقيقي دايمًا.
    final m = '${e.message} ${e.code ?? ''}'.toLowerCase();
    if (m.contains('invalid_credentials') ||
        m.contains('invalid login') ||
        (m.contains('invalid') && m.contains('credential'))) {
      return 'الإيميل أو كلمة السر غلط.';
    }
    if (m.contains('email_not_confirmed') || m.contains('not confirmed')) {
      return 'الإيميل لسه مش متأكد — افتح اللينك اللي اتبعتلك.';
    }
    if (m.contains('already registered') ||
        m.contains('already been registered') ||
        m.contains('user_already_exists')) {
      return 'الإيميل ده متسجل قبل كده — جرّب تدخل بدل ما تعمل حساب.';
    }
    if (m.contains('weak_password') ||
        m.contains('password should be') ||
        m.contains('password is too short')) {
      return 'كلمة السر ضعيفة — 6 حروف على الأقل.';
    }
    return 'مش قادر أدخل: ${e.message}';
  }
}
