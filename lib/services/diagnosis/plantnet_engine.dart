import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/diagnosis.dart';
import 'diagnosis_engine.dart';
import 'local_engine.dart';

/// محرك رؤية حقيقي عبر Pl@ntNet (خطة Free: 500 تعريف في اليوم).
///
/// المفتاح بييجي وقت البناء فقط، ومش بيتحط جوه الـ APK كقيمة ثابتة:
///   flutter build apk --release --dart-define=NAKHEEL_PLANTNET_KEY=xxxx
/// (أي حد يفك الـ APK ويقرا القيمة اللي اتحطت بالطريقة دي برضه هيشوفها —
/// عشان كده الطريقة الصح إن النداء يتنقل لسيرفر لما المشروع يبقى بيزنس.)
///
/// لو النداء فشل (شبكة، مفتاح، كوتا) بيرجع للمحرك المحلي **وبيقول كده**
/// في اسم المحرك اللي بيتخزن مع الفحص.
class PlantNetEngine implements DiagnosisEngine {
  const PlantNetEngine({required this.apiKey, this.fallback = const LocalHeuristicEngine()});

  final String apiKey;
  final DiagnosisEngine fallback;

  static const _endpoint = 'https://my-api.plantnet.org/v2/diseases/identify';

  @override
  String get label => 'Pl@ntNet (أمراض النبات)';

  @override
  bool get isLocalOnly => false;

  @override
  Future<EngineResult> analyze({required String imagePath}) async {
    try {
      final uri = Uri.parse('$_endpoint?api-key=$apiKey&lang=ar');
      final request = http.MultipartRequest('POST', uri)
        ..fields['organs'] = 'auto'
        ..files.add(await http.MultipartFile.fromPath('images', imagePath));

      final streamed = await request.send().timeout(const Duration(seconds: 25));
      if (streamed.statusCode != 200) {
        return _fallbackWithReason(imagePath, 'HTTP ${streamed.statusCode}');
      }
      final body = jsonDecode(await streamed.stream.bytesToString()) as Map<String, dynamic>;
      final results = (body['results'] as List?) ?? const [];
      if (results.isEmpty) {
        return _fallbackWithReason(imagePath, 'مفيش نتايج');
      }

      final best = Map<String, dynamic>.from(results.first as Map);
      final score = (best['score'] as num?)?.toDouble() ?? 0.0;
      final disease = Map<String, dynamic>.from(
          (best['disease'] as Map?) ?? const <String, dynamic>{});
      final name = (disease['commonNames'] as List?)?.cast<String>().firstOrNull ??
          (disease['scientificName'] as String?) ??
          'مرض غير معروف';
      final eppo = (disease['eppoCode'] as String?) ?? '';

      final diagnosis = Diagnosis(
        id: 'diag-${DateTime.now().millisecondsSinceEpoch}',
        palmId: '',
        diseaseName: name,
        diseaseNameLatin: eppo.isEmpty ? '' : 'EPPO $eppo',
        severity: score > 0.7 ? 'إصابة واضحة' : 'إصابة محتملة',
        confidence: score,
        confirmedByExpert: false,
        expertName: 'مشتل البستان',
        symptoms: const ['النتيجة جاية من تحليل صورة بـ Pl@ntNet'],
        plan: const [
          TreatmentStep(order: 1, text: 'ابعت الصورة للمهندس في المشتل يأكد التشخيص قبل أي رش'),
          TreatmentStep(order: 2, text: 'متعملش علاج من غير تأكيد — العلاج الغلط بيضر النخلة'),
        ],
        product: null,
      );
      return EngineResult(diagnosis: diagnosis, engineLabel: label, localOnly: false);
    } catch (_) {
      return _fallbackWithReason(imagePath, 'فشل الاتصال');
    }
  }

  Future<EngineResult> _fallbackWithReason(String imagePath, String reason) async {
    final r = await fallback.analyze(imagePath: imagePath);
    return EngineResult(
      diagnosis: r.diagnosis,
      engineLabel: '${r.engineLabel} — بعد فشل Pl@ntNet ($reason)',
      localOnly: true,
    );
  }
}
