import 'dart:io';
import 'dart:math';

import 'package:image/image.dart' as img;

import '../../models/diagnosis.dart';
import 'diagnosis_engine.dart';

/// محرك محلي بسيط: بيقرا ألوان الصورة (نسبة البني والأصفر والأخضر) وبيختار
/// أقرب حالة من قاعدة الحالات. **ده مش ذكاء اصطناعي** ومش نموذج مدرّب —
/// ده قياس لون على الصورة. عشان كده كل نتيجة بتطلع معلّمة "محرك محلي".
class LocalHeuristicEngine implements DiagnosisEngine {
  const LocalHeuristicEngine();

  @override
  String get label => 'محرك محلي (تحليل ألوان) — مش ذكاء اصطناعي';

  @override
  bool get isLocalOnly => true;

  @override
  Future<EngineResult> analyze({required String imagePath}) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw const DiagnosisEngineException('الصورة مش موجودة على الجهاز');
    }

    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const DiagnosisEngineException('مش قادر أقرا الصورة — جرّب صورة تانية');
    }

    final small = img.copyResize(decoded, width: 64);
    var brown = 0, yellow = 0, green = 0, dark = 0, total = 0;

    for (final p in small) {
      final r = p.r.toInt(), g = p.g.toInt(), b = p.b.toInt();
      total++;
      final lum = (0.299 * r + 0.587 * g + 0.114 * b);
      if (lum < 55) {
        dark++;
      } else if (r > 70 && r > g + 18 && g > b + 10) {
        brown++;
      } else if (r > 120 && g > 110 && b < g - 35) {
        yellow++;
      } else if (g > r + 8 && g > b + 8) {
        green++;
      }
    }

    final brownRatio = brown / total;
    final yellowRatio = yellow / total;
    final darkRatio = dark / total;
    final greenRatio = green / total;

    if (brownRatio > 0.10 || darkRatio > 0.34) {
      final conf = (0.70 + min(0.25, brownRatio * 1.6 + darkRatio * 0.3)).clamp(0.70, 0.95);
      return _wrap(_weevil(conf.toDouble()));
    }
    if (yellowRatio > 0.08) {
      final conf = (0.62 + min(0.24, yellowRatio * 1.8)).clamp(0.62, 0.88);
      return _wrap(_deficiency(conf.toDouble()));
    }
    if (greenRatio > 0.35) {
      return _wrap(_healthy(greenRatio));
    }
    return _wrap(_weevil(0.70));
  }

  EngineResult _wrap(Diagnosis d) => EngineResult(diagnosis: d, engineLabel: label, localOnly: true);

  Diagnosis _weevil(double confidence) => Diagnosis(
        id: 'diag-${DateTime.now().millisecondsSinceEpoch}',
        palmId: '',
        diseaseName: 'سوسة النخيل الحمراء',
        diseaseNameLatin: 'Rhynchophorus ferrugineus',
        severity: 'إصابة مبكرة',
        confidence: confidence,
        confirmedByExpert: false,
        expertName: 'مشتل البستان',
        symptoms: const [
          'نشارة خشب بنية عند قاعدة السعف',
          'اصفرار في السعف الأوسط وسيولة رائحة تخمّر',
          'ثقب دخول صغير في الجذع على ارتفاع متر',
        ],
        plan: const [
          TreatmentStep(order: 1, text: 'اقطع السعف المصاب وحرقه بعيد عن الحوض — النهاردة'),
          TreatmentStep(order: 2, text: 'حقن الجذع بـ 50 مل محلول على 5 لتر ميه، مرة كل 15 يوم'),
          TreatmentStep(order: 3, text: 'علّق مصيدة فيرمون على مسافة 5 متر من النخلة'),
        ],
        product: const ProductOffer(name: 'محلول حقن النخيل', unit: '1 لتر · يكفي 6 نخلات', priceEgp: 340),
      );

  Diagnosis _deficiency(double confidence) => Diagnosis(
        id: 'diag-${DateTime.now().millisecondsSinceEpoch}',
        palmId: '',
        diseaseName: 'نقص بوتاسيوم',
        diseaseNameLatin: 'Potassium deficiency',
        severity: 'خفيف',
        confidence: confidence,
        confirmedByExpert: false,
        expertName: 'مشتل البستان',
        symptoms: const [
          'اصفرار وحرق في أطراف السعف القديم',
          'السعف الجديد أقصر من الطبيعي',
        ],
        plan: const [
          TreatmentStep(order: 1, text: 'رش سلفات بوتاسيوم 500 جم لكل نخلة مع مية الري'),
          TreatmentStep(order: 2, text: 'كرّر الرش بعد 21 يوم'),
        ],
        product: const ProductOffer(name: 'سلفات بوتاسيوم', unit: '5 كجم · يكفي 10 نخلات', priceEgp: 210),
      );

  Diagnosis _healthy(double greenRatio) => Diagnosis(
        id: 'diag-${DateTime.now().millisecondsSinceEpoch}',
        palmId: '',
        diseaseName: 'مفيش إصابة واضحة',
        diseaseNameLatin: 'No visible symptoms',
        severity: 'سليمة',
        confidence: (0.55 + min(0.3, greenRatio * 0.5)).clamp(0.55, 0.85).toDouble(),
        confirmedByExpert: false,
        expertName: 'مشتل البستان',
        symptoms: const ['السعف أخضر ونسبة الأجزاء البنية منخفضة'],
        plan: const [
          TreatmentStep(order: 1, text: 'كمّل الري المعتاد وافحص النخلة كل 30 يوم'),
        ],
        product: null,
      );
}
