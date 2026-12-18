import 'package:flutter_test/flutter_test.dart';
import 'package:nakheel/models/order.dart';
import 'package:nakheel/models/palm.dart';
import 'package:nakheel/services/auth/key_value_store.dart';
import 'package:nakheel/services/storage/nakheel_store.dart';

void main() {
  test('orders and palms survive an app restart', () async {
    final kv = InMemoryKeyValueStore();
    final store = NakheelStore(kv);
    await store.load();

    await store.addOrder(Order(
      id: 'o1',
      title: 'محلول حقن النخيل',
      lines: const [OrderLine(name: 'محلول حقن النخيل', qty: 1, price: 340)],
      total: 515,
      address: 'أبو الريش',
      slot: 'بكرة · 8 – 11 ص',
      createdAt: DateTime(2026, 12, 18, 10),
    ));
    final palm = await store.addPalm(Palm(
      id: 'p1',
      name: 'نخلة 12',
      variety: 'برتمودا',
      plot: 'حوض 7',
      createdAt: DateTime(2026, 12, 18),
    ));
    await store.addPalmEvent(
      palm.id,
      PalmEvent(title: 'فحص: سوسة النخيل', note: 'إصابة مبكرة', at: DateTime(2026, 12, 18), kind: 'diagnosis'),
    );

    // إعادة تشغيل: مخزن جديد فوق نفس التخزين
    final restarted = NakheelStore(kv);
    await restarted.load();

    expect(restarted.orders, hasLength(1));
    expect(restarted.orders.first.total, 515);
    expect(restarted.palms, hasLength(1));
    expect(restarted.palms.first.events, hasLength(1));
    expect(restarted.palms.first.health, lessThan(100));
  });

  test('a visit order and an order are both listed, newest first', () async {
    final store = NakheelStore(InMemoryKeyValueStore());
    await store.load();
    await store.addOrder(Order(
      id: 'a',
      title: 'زيارة مهندس',
      lines: const [OrderLine(name: 'زيارة', qty: 1, price: 150)],
      total: 150,
      address: 'أسوان',
      slot: 'في أقرب ميعاد',
      createdAt: DateTime(2026, 12, 18, 9),
      kind: 'visit',
    ));
    await store.addOrder(Order(
      id: 'b',
      title: 'محلول',
      lines: const [OrderLine(name: 'محلول', qty: 1, price: 340)],
      total: 340,
      address: 'أسوان',
      slot: 'بكرة',
      createdAt: DateTime(2026, 12, 18, 11),
    ));
    expect(store.orders.map((o) => o.id).toList(), ['b', 'a']);
  });
}
