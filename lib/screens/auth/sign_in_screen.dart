import 'package:flutter/material.dart';

import '../../auth/auth_scope.dart';
import '../../services/auth/auth_repository.dart';
import '../../theme/app_theme.dart';
import 'auth_widgets.dart';
import 'sign_up_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, this.onSignedIn});

  final ValueChanged<Account>? onSignedIn;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final account = await AuthScope.of(context)
          .signIn(
            email: _email.text.trim(), password: _password.text.trim());
      if (!mounted) return;
      widget.onSignedIn?.call(account);
      Navigator.of(context).popUntil((r) => r.isFirst);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'مش قادر أدخل: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('دخول', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
        foregroundColor: AppColors.ink,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
          children: [
            const SizedBox(height: 6),
            GoogleButton(onPressed: () => showGoogleDemoSheet(context)),
            const SizedBox(height: 18),
            const Divider(color: AppColors.line),
            const SizedBox(height: 8),
            if (_error != null) AuthError(message: _error!),
            AuthField(
                controller: _email,
                label: 'البريد الإلكتروني',
                hint: 'name@example.com',
                keyboard: TextInputType.emailAddress),
            AuthField(
                controller: _password,
                label: 'كلمة السر',
                obscure: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _busy ? null : _submit()),
            const SizedBox(height: 8),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                    : const Text('دخول'),
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => SignUpScreen(onSignedIn: widget.onSignedIn)),
                ),
                child: const Text('مفيش حساب؟ اعمل واحد',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.g600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
