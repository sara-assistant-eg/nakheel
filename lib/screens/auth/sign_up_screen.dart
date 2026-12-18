import 'package:flutter/material.dart';

import '../../auth/auth_scope.dart';
import '../../services/auth/auth_repository.dart';
import '../../theme/app_theme.dart';
import 'auth_widgets.dart';
import 'sign_in_screen.dart';

/// تسجيل جديد: جوجل (ديمو) أولًا، وبعده الاسم والواتساب والوظيفة والعنوان.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, this.onSignedIn});

  final ValueChanged<Account>? onSignedIn;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _job = TextEditingController();
  final _address = TextEditingController();
  final _password = TextEditingController();

  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _job.dispose();
    _address.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final account = await AuthScope.of(context).signUp(
        name: _name.text,
        email: _email.text.trim(),
        phone: _phone.text,
        job: _job.text,
        address: _address.text,
        password: _password.text.trim(),
      );
      if (!mounted) return;
      widget.onSignedIn?.call(account);
      Navigator.of(context).popUntil((r) => r.isFirst);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'مش قادر أعمل الحساب: $e');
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
        title: const Text('حساب جديد', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
        foregroundColor: AppColors.ink,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
          children: [
            const Text(
              'ابدأ بحساب جوجل عشان البريد يتملّى لوحده، أو اكتبه تحت.',
              style: TextStyle(fontSize: 12.5, color: AppColors.muted, fontWeight: FontWeight.w600, height: 1.7),
            ),
            const SizedBox(height: 14),
            GoogleButton(
              label: 'سجّل بحساب جوجل',
              onPressed: () => showGoogleDemoSheet(context),
            ),
            const SizedBox(height: 18),
            const Divider(color: AppColors.line),
            const SizedBox(height: 8),
            if (_error != null) AuthError(message: _error!),
            AuthField(controller: _name, label: 'الاسم', hint: 'محمد عبد الله'),
            AuthField(
                controller: _email,
                label: 'البريد الإلكتروني',
                hint: 'name@example.com',
                keyboard: TextInputType.emailAddress),
            AuthField(
                controller: _phone,
                label: 'رقم الواتساب',
                hint: '01xxxxxxxxx',
                keyboard: TextInputType.phone),
            AuthField(controller: _job, label: 'الوظيفة', hint: 'مزارع / مهندس زراعي'),
            AuthField(controller: _address, label: 'العنوان', hint: 'أبو الريش قبلي — أسوان'),
            AuthField(
                controller: _password,
                label: 'كلمة السر',
                hint: '6 حروف على الأقل',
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
                    : const Text('إنشاء الحساب'),
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => SignInScreen(onSignedIn: widget.onSignedIn)),
                ),
                child: const Text('عندي حساب بالفعل — دخول',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.g600)),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'الحساب بيتخزّن على الجهاز بس، وكلمة السر بتتخزّن مشفّرة (PBKDF2) — مش نص صريح.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.5, color: Color(0xFF9AA79F), height: 1.7, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
