import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// عنوان قسم + لينك على الشمال — زي "آخر فحص / كل الفحوصات" في الشاشة الرئيسية.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.action});

  final String title;
  final String? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
          if (action != null)
            Text(action!,
                style: const TextStyle(
                    fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.g600)),
        ],
      ),
    );
  }
}
