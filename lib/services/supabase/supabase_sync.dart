import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/diagnosis_record.dart';
import '../../models/order.dart';
import '../../models/palm.dart';
import '../storage/nakheel_store.dart';

/// مزامنة بسيطة في اتجاه واحد: كل حاجة بتتحفظ على الجهاز الأول (عشان التطبيق
/// يشتغل من غير نت)، وبعدها بتتبعت نسخة للسيرفر لو فيه حساب مسجّل دخول.
///
/// القراءة لسه من الجهاز. RLS على السيرفر بتمنع أي مستخدم يشوف صفوف غيره،
/// وده متختبر بحسابين حقيقيين (شوف supabase/README.md).
class SupabaseSync implements SyncSink {
  SupabaseSync(this._client);

  final SupabaseClient _client;

  String? get _uid => _client.auth.currentUser?.id;

  Future<void> pushOrder(Order order) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _client.from('orders').upsert({
        'user_id': uid,
        'local_id': order.id,
        'title': order.title,
        'total': order.total,
        'address': order.address,
        'slot': order.slot,
        'status': order.status,
        'kind': order.kind,
        'lines': order.lines.map((l) => l.toJson()).toList(),
        'created_at': order.createdAt.toUtc().toIso8601String(),
      }, onConflict: 'user_id,local_id');
    } catch (_) {
      // المزامنة مش شرط لنجاح الطلب: الطلب اتحفظ على الجهاز خلاص.
    }
  }

  Future<void> pushPalm(Palm palm) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _client.from('palms').upsert({
        'user_id': uid,
        'local_id': palm.id,
        'name': palm.name,
        'variety': palm.variety,
        'plot': palm.plot,
        'health': palm.health,
        'created_at': palm.createdAt.toUtc().toIso8601String(),
      }, onConflict: 'user_id,local_id');
    } catch (_) {}
  }

  Future<void> pushDiagnosis(DiagnosisRecord record) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _client.from('diagnoses').upsert({
        'user_id': uid,
        'local_id': record.diagnosis.id,
        'palm_local_id': record.diagnosis.palmId,
        'disease_name': record.diagnosis.diseaseName,
        'severity': record.diagnosis.severity,
        'confidence': record.diagnosis.confidence,
        'engine_label': record.engineLabel,
        'local_only': record.localOnly,
        'image_path': record.imagePath,
        'plan': record.diagnosis.plan.map((s) => {'order': s.order, 'text': s.text}).toList(),
        'at': record.at.toUtc().toIso8601String(),
      }, onConflict: 'user_id,local_id');
    } catch (_) {}
  }
}
