import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../services/auth/auth_repository.dart';
import 'auth_widgets.dart';
import 'sign_in_screen.dart';
import 'sign_up_screen.dart';

/// أول شاشة قبل الدخول: جوجل (ديمو) أو بريد.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.onSignedIn});

  /// لازم تتوصّل من فوق، وإلا الدخول بينجح والتطبيق يفضل على شاشة الترحيب.
  final ValueChanged<Account>? onSignedIn;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF17553F), AppColors.g900],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: 3),
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.10),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: Colors.white.withOpacity(.18)),
                  ),
                  child: const Icon(Icons.eco_outlined, color: Color(0xFFF4E7C3), size: 40),
                ),
                const SizedBox(height: 22),
                const Text('نخيل',
                    style: TextStyle(
                        fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 8),
                const Text(
                  'افحص نخيلك، اعرف المشكلة، والدوا يوصلك للحوض.',
                  style: TextStyle(
                      fontSize: 13.5, height: 1.8, color: Color(0xFFCFE3D8), fontWeight: FontWeight.w600),
                ),
                const Spacer(flex: 4),
                GoogleButton(onPressed: () => showGoogleDemoSheet(context)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SignUpScreen(onSignedIn: onSignedIn)),
                    ),
                    child: const Text('اعمل حساب جديد'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 54,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SignInScreen(onSignedIn: onSignedIn)),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.white.withOpacity(.35), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('عندي حساب — دخول',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 26),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
