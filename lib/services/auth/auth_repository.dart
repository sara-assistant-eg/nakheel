/// بيانات الحساب — بدون أي حقل لكلمة السر.
class Account {
  const Account({
    required this.email,
    required this.name,
    required this.phone,
    required this.job,
    required this.address,
    required this.createdAt,
  });

  final String email;
  final String name;
  final String phone;
  final String job;
  final String address;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'email': email,
        'name': name,
        'phone': phone,
        'job': job,
        'address': address,
        'createdAt': createdAt.toIso8601String(),
      };

  static Account fromJson(Map<String, dynamic> j) => Account(
        email: j['email'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String,
        job: (j['job'] ?? '') as String,
        address: (j['address'] ?? '') as String,
        createdAt: DateTime.tryParse((j['createdAt'] ?? '') as String) ?? DateTime.now(),
      );
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// واجهة واحدة، وتنفيذين: محلي (مستخدم هنا) وسيرفر لاحقًا.
abstract class AuthRepository {
  Future<Account?> currentAccount();
  Future<Account> signUp({
    required String name,
    required String email,
    required String phone,
    required String job,
    required String address,
    required String password,
  });
  Future<Account> signIn({required String email, required String password});
  Future<void> signOut();
}
