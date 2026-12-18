import 'package:flutter/material.dart';

import '../services/storage/store_scope.dart';
import '../theme/app_theme.dart';

/// طلباتي — كل الطلبات المحفوظة على الجهاز.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final orders = store.orders;

    return Scaffold(
      backgroundColor: AppColors.sand,
      appBar: embedded
          ? null
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: const Text('طلباتي',
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
              foregroundColor: AppColors.ink,
            ),
      body: orders.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(34),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.shopping_bag_outlined, size: 46, color: Color(0xFFB6BFB8)),
                    SizedBox(height: 14),
                    Text('مفيش طلبات لسه',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                    SizedBox(height: 6),
                    Text('اطلب علاج من شاشة الفحص، وهيظهر هنا.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 12, color: AppColors.muted, height: 1.7, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(20, embedded ? 8 : 4, 20, 120),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final o = orders[i];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(color: Color(0x0F12211B), blurRadius: 10, offset: Offset(0, 2))
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(o.title,
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.g100,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(o.status,
                                style: const TextStyle(
                                    fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.g700)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('${o.total} ج.م · ${o.slot}',
                          style: const TextStyle(
                              fontSize: 11.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(o.address,
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFF9AA79F), fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(_date(o.createdAt),
                          style: const TextStyle(
                              fontSize: 10, color: Color(0xFFB6BFB8), fontWeight: FontWeight.w600)),
                    ],
                  ),
                );
              },
            ),
    );
  }

  static String _date(DateTime d) =>
      '${d.day}/${d.month}/${d.year} — ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
