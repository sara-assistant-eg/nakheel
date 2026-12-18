import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// زر جوجل — **ديمو**. مش مربوط بـ OAuth، وبيفتح رسالة توضيح.
class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key, required this.onPressed, this.label = 'كمّل بحساب جوجل'});

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.line, width: 1.5),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: const Color(0xFFE3DCCB), width: 1.4),
              ),
              alignment: Alignment.center,
              child: const Text('G',
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF4285F4))),
            ),
            const SizedBox(width: 10),
            Text(label,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.amberLight,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text('ديمو',
                  style: TextStyle(
                      fontSize: 9.5, fontWeight: FontWeight.w800, color: Color(0xFF8A5A0B))),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthField extends StatefulWidget {
  const AuthField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.keyboard,
    this.obscure = false,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputType? keyboard;
  final bool obscure;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  /// كلمة السر مخفية في الأول، والعين بتوريها من غير ما تلمس النص.
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: widget.controller,
        keyboardType: widget.keyboard,
        obscureText: widget.obscure && _hidden,
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: widget.textInputAction,
        onSubmitted: widget.onSubmitted,
        textDirection: TextDirection.rtl,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          filled: true,
          fillColor: Colors.white,
          labelStyle: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFFB6BFB8)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          suffixIcon: widget.obscure
              ? TextButton(
                  onPressed: () => setState(() => _hidden = !_hidden),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(56, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 18,
                        color: AppColors.g600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _hidden ? 'إظهار' : 'إخفاء',
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.g600),
                      ),
                    ],
                  ),
                )
              : null,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.line, width: 1.4),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.g600, width: 1.8),
          ),
        ),
      ),
    );
  }
}

class AuthError extends StatelessWidget {
  const AuthError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.redLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 16, color: AppColors.red),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.red)),
          ),
        ],
      ),
    );
  }
}

void showGoogleDemoSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('تسجيل جوجل — ديمو',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          SizedBox(height: 8),
          Text(
            'الزرار موجود في التصميم، لكنه مش مربوط بـ OAuth في النسخة دي: '
            'محتاج Google Cloud client ومفتاح SHA-1 للتوقيع يتسجّل. '
            'استخدم البريد وكلمة السر — الحساب بيشتغل ويتخزّن على الجهاز فعلًا.',
            style: TextStyle(fontSize: 12.5, height: 1.8, fontWeight: FontWeight.w600, color: AppColors.muted),
          ),
          SizedBox(height: 16),
        ],
      ),
    ),
  );
}
