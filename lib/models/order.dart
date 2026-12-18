import 'dart:math';

/// طلب محفوظ على الجهاز.
class Order {
  const Order({
    required this.id,
    required this.title,
    required this.lines,
    required this.total,
    required this.address,
    required this.slot,
    required this.createdAt,
    this.status = 'جديد',
    this.kind = 'order',
  });

  final String id;
  final String title;
  final List<OrderLine> lines;
  final int total;
  final String address;
  final String slot;
  final DateTime createdAt;
  final String status;
  final String kind; // order | visit

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'lines': lines.map((l) => l.toJson()).toList(),
        'total': total,
        'address': address,
        'slot': slot,
        'createdAt': createdAt.toIso8601String(),
        'status': status,
        'kind': kind,
      };

  static Order fromJson(Map<String, dynamic> j) => Order(
        id: j['id'] as String,
        title: j['title'] as String,
        lines: (j['lines'] as List).map((e) => OrderLine.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
        total: (j['total'] as num).toInt(),
        address: j['address'] as String,
        slot: j['slot'] as String,
        createdAt: DateTime.tryParse(j['createdAt'] as String) ?? DateTime.now(),
        status: (j['status'] ?? 'جديد') as String,
        kind: (j['kind'] ?? 'order') as String,
      );
}

class OrderLine {
  const OrderLine({required this.name, required this.qty, required this.price});

  final String name;
  final int qty;
  final int price;

  Map<String, dynamic> toJson() => {'name': name, 'qty': qty, 'price': price};

  static OrderLine fromJson(Map<String, dynamic> j) => OrderLine(
        name: j['name'] as String,
        qty: (j['qty'] as num).toInt(),
        price: (j['price'] as num).toInt(),
      );
}

String newId(String prefix) {
  final r = Random();
  return '$prefix-${DateTime.now().millisecondsSinceEpoch}-${r.nextInt(9999)}';
}
