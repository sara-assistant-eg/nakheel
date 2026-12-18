import 'diagnosis.dart';

/// فحص محفوظ: النتيجة + الصورة + المحرك اللي ولّدها + الوقت.
class DiagnosisRecord {
  const DiagnosisRecord({
    required this.diagnosis,
    required this.imagePath,
    required this.engineLabel,
    required this.localOnly,
    required this.at,
  });

  final Diagnosis diagnosis;
  final String imagePath;
  final String engineLabel;
  final bool localOnly;
  final DateTime at;

  Map<String, dynamic> toJson() => {
        'id': diagnosis.id,
        'palmId': diagnosis.palmId,
        'diseaseName': diagnosis.diseaseName,
        'diseaseNameLatin': diagnosis.diseaseNameLatin,
        'severity': diagnosis.severity,
        'confidence': diagnosis.confidence,
        'expert': diagnosis.expertName,
        'symptoms': diagnosis.symptoms,
        'plan': diagnosis.plan.map((s) => {'order': s.order, 'text': s.text}).toList(),
        'product': diagnosis.product == null
            ? null
            : {
                'name': diagnosis.product!.name,
                'unit': diagnosis.product!.unit,
                'price': diagnosis.product!.priceEgp,
              },
        'imagePath': imagePath,
        'engineLabel': engineLabel,
        'localOnly': localOnly,
        'at': at.toIso8601String(),
      };

  static DiagnosisRecord fromJson(Map<String, dynamic> j) {
    final product = j['product'] as Map?;
    return DiagnosisRecord(
      diagnosis: Diagnosis(
        id: j['id'] as String,
        palmId: (j['palmId'] ?? '') as String,
        diseaseName: j['diseaseName'] as String,
        diseaseNameLatin: (j['diseaseNameLatin'] ?? '') as String,
        severity: j['severity'] as String,
        confidence: (j['confidence'] as num).toDouble(),
        confirmedByExpert: false,
        expertName: (j['expert'] ?? '') as String,
        symptoms: (j['symptoms'] as List).map((e) => e as String).toList(),
        plan: (j['plan'] as List)
            .map((e) => TreatmentStep(
                  order: (e['order'] as num).toInt(),
                  text: e['text'] as String,
                ))
            .toList(),
        product: product == null
            ? null
            : ProductOffer(
                name: product['name'] as String,
                unit: product['unit'] as String,
                priceEgp: (product['price'] as num).toInt(),
              ),
      ),
      imagePath: (j['imagePath'] ?? '') as String,
      engineLabel: (j['engineLabel'] ?? '') as String,
      localOnly: (j['localOnly'] ?? true) as bool,
      at: DateTime.tryParse(j['at'] as String) ?? DateTime.now(),
    );
  }
}
