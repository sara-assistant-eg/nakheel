import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../models/diagnosis_record.dart';
import '../../models/order.dart';
import '../../models/palm.dart';
import '../auth/key_value_store.dart';

/// أي وجهة مزامنة خارجية (Supabase حاليًا). التطبيق بيكتب محليًا الأول،
/// وبعدين بينادي الوجهة دي لو فيه حساب مسجّل دخول.
abstract class SyncSink {
  Future<void> pushOrder(Order order);
  Future<void> pushPalm(Palm palm);
  Future<void> pushDiagnosis(DiagnosisRecord record);
}

/// كل بيانات المستخدم اللي بتفضل بعد ما التطبيق يتقفل:
/// الطلبات، النخل، وسجل الفحوصات. المصدر الأساسي على الجهاز.
class NakheelStore extends ChangeNotifier {
  NakheelStore(this._store);

  final KeyValueStore _store;
  SyncSink? _sync;

  /// بتتربط وقت التشغيل لو Supabase متظبّط.
  void attachSync(SyncSink? sync) => _sync = sync;

  static const _ordersKey = 'nakheel.orders.v1';
  static const _palmsKey = 'nakheel.palms.v1';
  static const _diagnosesKey = 'nakheel.diagnoses.v1';

  List<Order> _orders = [];
  List<Palm> _palms = [];
  List<DiagnosisRecord> _diagnoses = [];
  bool _ready = false;

  List<Order> get orders => List.unmodifiable(_orders);
  List<Palm> get palms => List.unmodifiable(_palms);
  List<DiagnosisRecord> get diagnoses => List.unmodifiable(_diagnoses);
  bool get isReady => _ready;
  DiagnosisRecord? get lastDiagnosis => _diagnoses.isEmpty ? null : _diagnoses.first;

  Future<void> load() async {
    _orders = await _readList(_ordersKey, Order.fromJson);
    _palms = await _readList(_palmsKey, Palm.fromJson);
    _diagnoses = await _readList(_diagnosesKey, DiagnosisRecord.fromJson);
    _ready = true;
    notifyListeners();
  }

  Future<Order> addOrder(Order order) async {
    _orders = [order, ..._orders];
    await _writeList(_ordersKey, _orders.map((o) => o.toJson()).toList());
    notifyListeners();
    await _sync?.pushOrder(order);
    return order;
  }

  Future<Palm> addPalm(Palm palm) async {
    _palms = [..._palms, palm];
    await _writeList(_palmsKey, _palms.map((p) => p.toJson()).toList());
    notifyListeners();
    await _sync?.pushPalm(palm);
    return palm;
  }

  Future<void> addPalmEvent(String palmId, PalmEvent event) async {
    final i = _palms.indexWhere((p) => p.id == palmId);
    if (i < 0) return;
    _palms[i].events.insert(0, event);
    if (event.kind == 'diagnosis') {
      _palms[i].health = (_palms[i].health - 12).clamp(10, 100);
    } else if (event.kind == 'treatment') {
      _palms[i].health = (_palms[i].health + 6).clamp(10, 100);
    }
    await _writeList(_palmsKey, _palms.map((p) => p.toJson()).toList());
    notifyListeners();
  }

  Future<DiagnosisRecord> addDiagnosis(DiagnosisRecord record) async {
    _diagnoses = [record, ..._diagnoses].take(30).toList();
    await _writeList(_diagnosesKey, _diagnoses.map((d) => d.toJson()).toList());
    notifyListeners();
    await _sync?.pushDiagnosis(record);
    return record;
  }

  Future<List<T>> _readList<T>(String key, T Function(Map<String, dynamic>) fromJson) async {
    final raw = await _store.read(key);
    if (raw == null || raw.isEmpty) return <T>[];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return <T>[];
    }
  }

  Future<void> _writeList(String key, List<Map<String, dynamic>> rows) =>
      _store.write(key, jsonEncode(rows));
}
