import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// الزرار السفلي الثابت (اطلب العلاج / أكّد الطلب).
class PrimaryCta extends StatelessWidget {
  const PrimaryCta({super.key, required this.label, required this.amountEgp, this.onPressed});

  final String label;
  final int amountEgp;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00FBF7EF), AppColors.sand],
          stops: [0, 0.34],
        ),
      ),
      child: SizedBox(
        height: 56,
        child: ElevatedButton(
          onPressed: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label),
              Container(
                width: 1,
                height: 20,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: Colors.white24,
              ),
              Text('$amountEgp ج.م'),
            ],
          ),
        ),
      ),
    );
  }
}
