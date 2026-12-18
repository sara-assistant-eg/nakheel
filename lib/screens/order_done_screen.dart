import 'package:flutter/material.dart';

import '../models/order.dart';
import '../theme/app_theme.dart';

class OrderDoneScreen extends StatelessWidget {
  const OrderDoneScreen({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(color: AppColors.g100, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, size: 44, color: AppColors.g700),
              ),
              const SizedBox(height: 20),
              const Text('تم الطلب',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('${order.title} — ${order.total} ج.م\n${order.slot}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 13, height: 1.8, color: AppColors.muted, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              const Text('الطلب محفوظ على الجهاز وظهر في "طلباتي".',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Color(0xFF9AA79F), fontWeight: FontWeight.w600)),
              const SizedBox(height: 26),
              SizedBox(
                height: 52,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                  child: const Text('تمام'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
