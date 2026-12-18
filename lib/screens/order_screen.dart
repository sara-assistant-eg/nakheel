import 'package:flutter/material.dart';

import '../auth/session_scope.dart';
import '../config.dart';
import '../models/diagnosis_record.dart';
import '../models/order.dart';
import '../services/storage/store_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_cta.dart';
import 'order_done_screen.dart';

/// تأكيد الطلب. الطلب بيتحفظ فعلًا على الجهاز وبيظهر في "طلباتي".
class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key, required this.record});

  final DiagnosisRecord record;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  int _slot = 0;
  bool _visit = true;
  bool _busy = false;
  String _address = '';

  static const _slots = [
    ('بكرة', '8 – 11 ص'),
    ('بكرة', '4 – 7 م'),
    ('الحد', '8 – 11 ص'),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_address.isEmpty) {
      _address = SessionScope.maybeOf(context)?.address ?? 'أبو الريش قبلي — أسوان';
    }
  }

  int get _productPrice => widget.record.diagnosis.product?.priceEgp ?? 0;
  int get _total => _productPrice + (_visit ? AppConfig.visitFee : 0) + AppConfig.deliveryFee;

  Future<void> _editAddress() async {
    final c = TextEditingController(text: _address);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('عنوان التوصيل', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
        content: TextField(
          controller: c,
          maxLines: 2,
          decoration: const InputDecoration(hintText: 'الحوض / القرية / علامة مميزة'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ')),
        ],
      ),
    );
    if (ok == true && c.text.trim().isNotEmpty) {
      setState(() => _address = c.text.trim());
    }
  }

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final slot = '${_slots[_slot].$1} · ${_slots[_slot].$2}';
    final lines = <OrderLine>[
      OrderLine(name: widget.record.diagnosis.product!.name, qty: 1, price: _productPrice),
      if (_visit) const OrderLine(name: 'زيارة مهندس', qty: 1, price: AppConfig.visitFee),
      const OrderLine(name: 'التوصيل للحوض', qty: 1, price: AppConfig.deliveryFee),
    ];
    final order = Order(
      id: newId('order'),
      title: widget.record.diagnosis.product!.name,
      lines: lines,
      total: _total,
      address: _address,
      slot: slot,
      createdAt: DateTime.now(),
    );
    await StoreScope.of(context).addOrder(order);
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => OrderDoneScreen(order: order)),
    );
  }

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
                Padding(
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
                ),
                _Card(
                  title: 'التوصيل لـ',
                  action: 'تعديل',
                  onAction: _editAddress,
                  child: Row(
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_address,
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 2),
                            const Text('التوصيل على الحوض — مش على البيت',
                                style: TextStyle(
                                    fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _Card(
                  title: 'ميعاد التوصيل',
                  child: Column(
                    children: [
                      Row(
                        children: [
                          for (var i = 0; i < _slots.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: _Slot(
                                day: _slots[i].$1,
                                hours: _slots[i].$2,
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
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('زيارة مهندس مع التوصيل',
                                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                                Text('يفحص 6 نخلات + يوريك طريقة الحقن',
                                    style: TextStyle(
                                        fontSize: 10.5,
                                        color: AppColors.muted,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                          Switch(
                            value: _visit,
                            activeColor: AppColors.g600,
                            onChanged: (v) => setState(() => _visit = v),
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
                      _PayRow(label: 'محفظة إلكترونية (قريبًا)', selected: false),
                    ],
                  ),
                ),
                _Card(
                  title: 'ملخص الطلب',
                  child: Column(
                    children: [
                      _SumRow('${widget.record.diagnosis.product!.name} × 1', '$_productPrice ج.م'),
                      if (_visit) _SumRow('زيارة مهندس', '${AppConfig.visitFee} ج.م'),
                      _SumRow('التوصيل للحوض', '${AppConfig.deliveryFee} ج.م'),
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
                label: _busy ? 'بيتحفظ…' : 'أكّد الطلب',
                amountEgp: _total,
                onPressed: _busy ? null : _confirm,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child, this.action, this.onAction});

  final String title;
  final Widget child;
  final String? action;
  final VoidCallback? onAction;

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
                GestureDetector(
                  onTap: onAction,
                  child: Text(action!,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.g600, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.day, required this.hours, required this.selected, required this.onTap});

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
              color: selected ? AppColors.g600 : AppColors.line, width: selected ? 1.5 : 1),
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
          Text(label,
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.ink : AppColors.muted)),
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
