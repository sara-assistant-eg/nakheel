import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/auth_scope.dart';
import 'auth/session_scope.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth/auth_repository.dart';
import 'services/auth/key_value_store.dart';
import 'services/auth/local_auth_repository.dart';
import 'services/storage/nakheel_store.dart';
import 'services/supabase/supabase_auth_repository.dart';
import 'services/supabase/supabase_config.dart';
import 'services/supabase/supabase_sync.dart';
import 'services/storage/prefs_store.dart';
import 'services/storage/store_scope.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = NakheelStore(await PrefsKeyValueStore.open());

  // لو Supabase متظبّط: الحساب على السيرفر والبيانات بتتزامن معاه.
  // لو لأ (أو الاتصال فشل): التطبيق بيكمل محليًا زي الأول.
  AuthRepository repository = LocalAuthRepository(SecureKeyValueStore());
  if (SupabaseConfig.isConfigured) {
    try {
      await Supabase.initialize(url: SupabaseConfig.url, anonKey: SupabaseConfig.anonKey);
      final client = Supabase.instance.client;
      repository = SupabaseAuthRepository(client);
      store.attachSync(SupabaseSync(client));
    } catch (_) {
      // السيرفر متظبّط بس مش موصول: مينفعش نرجع للتخزين المحلي، لأن الحساب
      // مش موجود عليه وهتبقى الرسالة "كلمة السر غلط" وهي غلط.
      repository = const ServerUnreachableAuth();
    }
  }

  await store.load();
  runApp(NakheelApp(repository: repository, store: store));
}

class NakheelApp extends StatefulWidget {
  const NakheelApp({super.key, required this.repository, required this.store});

  final AuthRepository repository;
  final NakheelStore store;

  @override
  State<NakheelApp> createState() => _NakheelAppState();
}

class _NakheelAppState extends State<NakheelApp> {
  Account? _account;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final account = await widget.repository.currentAccount();
    if (!mounted) return;
    setState(() {
      _account = account;
      _loading = false;
    });
  }

  /// الدخول أو التسجيل بينجح على السيرفر، والتطبيق لازم يعرف فورًا.
  void _onSignedIn(Account account) {
    if (!mounted) return;
    setState(() => _account = account);
  }

  Future<void> _signOut() async {
    await widget.repository.signOut();
    if (!mounted) return;
    setState(() => _account = null);
  }

  @override
  Widget build(BuildContext context) {
    final account = _account;
    Widget home;
    if (_loading) {
      home = const Scaffold(body: Center(child: CircularProgressIndicator()));
    } else if (account == null) {
      home = WelcomeScreen(onSignedIn: _onSignedIn);
    } else {
      home = HomeScreen(account: account, onSignOut: _signOut);
    }

    Widget app = MaterialApp(
      title: 'نخيل',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [Locale('ar', 'EG'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: home,
    );

    if (account != null) {
      app = SessionScope(account: account, child: app);
    }

    return AuthScope(
      repository: widget.repository,
      child: StoreScope(store: widget.store, child: app),
    );
  }
}

/// لما Supabase يبقى متظبّط بس مش موصول: بنقول للمستخدم الحقيقة بدل
/// ما نظهر له "كلمة السر غلط".
class ServerUnreachableAuth implements AuthRepository {
  const ServerUnreachableAuth();

  static const _message = 'مش قادر أوصل للسيرفر. اتأكد من الإنترنت وجرّب تاني.';

  @override
  Future<Account?> currentAccount() async => null;

  @override
  Future<Account> signIn({required String email, required String password}) async =>
      throw const AuthFailure(_message);

  @override
  Future<Account> signUp({
    required String name,
    required String email,
    required String phone,
    required String job,
    required String address,
    required String password,
  }) async =>
      throw const AuthFailure(_message);

  @override
  Future<void> signOut() async {}
}
