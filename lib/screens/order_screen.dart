import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/primary_cta.dart';

/// الشاشة 4 في design/04-order.png
/// TODO: إنشاء الطلب عبر ApiClient.createOrder — لسه مش متوصّل.
class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  int _slot = 0;
  bool _engineerVisit = true;

  int get _total => 340 + (_engineerVisit ? 150 : 0) + 25;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                const _Bar(),
                const _Card(
                  title: 'التوصيل لـ',
                  action: 'تعديل',
                  child: _Address(),
                ),
                _Card(
                  title: 'ميعاد التوصيل',
                  child: Column(
                    children: [
                      Row(
                        children: [
                          for (var i = 0; i < 3; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: _Slot(
                                day: ['بكرة', 'بكرة', 'الحد'][i],
                                hours: ['8 – 11 ص', '4 – 7 م', '8 – 11 ص'][i],
                                selected: _slot == i,
                                onTap: () => setState(() => _slot = i),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 13),
                      const Divider(height: 1, color: Color(0xFFF1EBDE)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text('زيارة مهندس مع التوصيل',
                                    style: TextStyle(
                                        fontSize: 12.5, fontWeight: FontWeight.w800)),
                                Text('يفحص 6 نخلات + يوريك طريقة الحقن',
                                    style: TextStyle(
                                        fontSize: 10.5,
                                        color: AppColors.muted,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                          Switch(
                            value: _engineerVisit,
                            activeColor: AppColors.g600,
                            onChanged: (v) => setState(() => _engineerVisit = v),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const _Card(
                  title: 'طريقة الدفع',
                  child: Column(
                    children: [
                      _PayRow(label: 'الدفع عند الاستلام', selected: true),
                      _PayRow(label: 'محفظة إلكترونية', selected: false),
                    ],
                  ),
                ),
                _Card(
                  title: 'ملخص الطلب',
                  child: Column(
                    children: [
                      const _SumRow('محلول حقن النخيل × 1', '340 ج.م'),
                      if (_engineerVisit) const _SumRow('زيارة مهندس', '150 ج.م'),
                      const _SumRow('التوصيل للحوض', '25 ج.م'),
                      const Divider(height: 20, color: AppColors.line),
                      _SumRow('الإجمالي', '$_total ج.م', bold: true),
                    ],
                  ),
                ),
                const SizedBox(height: 130),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: PrimaryCta(
                label: 'أكّد الطلب',
                amountEgp: _total,
                onPressed: () {
                  // TODO: ApiClient.createOrder(...)
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('الطلب لسه مش متوصّل بالباك-إند')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.chevron_right)),
          const Expanded(
            child: Text('تأكيد الطلب',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child, this.action});

  final String title;
  final Widget child;
  final String? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x0F12211B), blurRadius: 10, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
              if (action != null)
                Text(action!,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.g600, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _Address extends StatelessWidget {
  const _Address();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFFEDE7D7),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.place_outlined, color: AppColors.g700),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('حوض 7 — أبو الريش قبلي',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
              SizedBox(height: 2),
              Text('بعد مسجد القرية بـ 300 م · أسوان',
                  style: TextStyle(
                      fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({
    required this.day,
    required this.hours,
    required this.selected,
    required this.onTap,
  });

  final String day;
  final String hours;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: selected ? AppColors.g600 : AppColors.line,
              width: selected ? 1.5 : 1),
          color: selected ? const Color(0xFFF2F8F4) : Colors.transparent,
        ),
        child: Column(
          children: [
            Text(day,
                style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: selected ? AppColors.g700 : AppColors.ink)),
            Text(hours,
                style: const TextStyle(
                    fontSize: 9.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _PayRow extends StatelessWidget {
  const _PayRow({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              size: 20, color: selected ? AppColors.g600 : const Color(0xFFD8D2C4)),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _SumRow extends StatelessWidget {
  const _SumRow(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 14 : 11.5,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
      color: bold ? AppColors.ink : const Color(0xFF3A4A43),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
