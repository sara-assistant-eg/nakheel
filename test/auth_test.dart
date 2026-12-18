import 'package:flutter_test/flutter_test.dart';
import 'package:nakheel/services/auth/auth_repository.dart';
import 'package:nakheel/services/auth/key_value_store.dart';
import 'package:nakheel/services/auth/local_auth_repository.dart';
import 'package:nakheel/services/auth/password_hash.dart';

void main() {
  late InMemoryKeyValueStore store;
  late LocalAuthRepository repo;

  setUp(() {
    store = InMemoryKeyValueStore();
    repo = LocalAuthRepository(store);
  });

  test('sign up stores a hashed password, never the plain text', () async {
    await repo.signUp(
      name: 'محمد',
      email: 'Mohamed@Example.com ',
      phone: '01114938410',
      job: 'مزارع',
      address: 'أبو الريش',
      password: 'secret123',
    );
    final raw = await store.read('nakheel.users.v1');
    expect(raw, isNotNull);
    expect(raw!.contains('secret123'), isFalse);
    expect(raw.contains('pbkdf2\$'), isTrue);
    expect(raw.contains('mohamed@example.com'), isTrue);
  });

  test('sign up signs the account in and it survives a restart', () async {
    await repo.signUp(
      name: 'محمد',
      email: 'a@b.com',
      phone: '01114938410',
      job: 'مزارع',
      address: 'أسوان',
      password: 'secret123',
    );
    // مستودع جديد فوق نفس التخزين = إعادة تشغيل التطبيق
    final afterRestart = LocalAuthRepository(store);
    final account = await afterRestart.currentAccount();
    expect(account, isNotNull);
    expect(account!.email, 'a@b.com');
  });

  test('sign out clears the session, sign in restores it', () async {
    await repo.signUp(
      name: 'محمد',
      email: 'a@b.com',
      phone: '01114938410',
      job: '',
      address: '',
      password: 'secret123',
    );
    await repo.signOut();
    expect(await repo.currentAccount(), isNull);

    final account = await repo.signIn(email: 'A@B.com', password: 'secret123');
    expect(account.email, 'a@b.com');
    expect(await repo.currentAccount(), isNotNull);
  });

  test('wrong password and unknown email are refused', () async {
    await repo.signUp(
      name: 'محمد',
      email: 'a@b.com',
      phone: '01114938410',
      job: '',
      address: '',
      password: 'secret123',
    );
    await expectLater(
      repo.signIn(email: 'a@b.com', password: 'wrong'),
      throwsA(isA<AuthFailure>()),
    );
    await expectLater(
      repo.signIn(email: 'nobody@b.com', password: 'secret123'),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('duplicate email is refused', () async {
    await repo.signUp(
      name: 'محمد',
      email: 'a@b.com',
      phone: '01114938410',
      job: '',
      address: '',
      password: 'secret123',
    );
    await expectLater(
      repo.signUp(
        name: 'تاني',
        email: 'a@b.com',
        phone: '01114938410',
        job: '',
        address: '',
        password: 'secret123',
      ),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('two accounts with the same password get different hashes (salt)', () {
    final a = PasswordHash.create('secret123');
    final b = PasswordHash.create('secret123');
    expect(a, isNot(b));
    expect(PasswordHash.verify('secret123', a), isTrue);
    expect(PasswordHash.verify('secret124', a), isFalse);
  });
}
