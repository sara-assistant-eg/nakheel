/// نموذج نتيجة الفحص — مطابق للي ظاهر في design/03-diagnosis.png
class Diagnosis {
  final String id;
  final String palmId;
  final String diseaseName;      // مثال: سوسة النخيل الحمراء
  final String diseaseNameLatin; // Rhynchophorus ferrugineus
  final String severity;         // إصابة مبكرة / متوسطة / متأخرة
  final double confidence;       // 0..1
  final bool confirmedByExpert;
  final String expertName;
  final List<String> symptoms;
  final List<TreatmentStep> plan;
  final ProductOffer? product;

  const Diagnosis({
    required this.id,
    required this.palmId,
    required this.diseaseName,
    required this.diseaseNameLatin,
    required this.severity,
    required this.confidence,
    required this.confirmedByExpert,
    required this.expertName,
    required this.symptoms,
    required this.plan,
    this.product,
  });
}

class TreatmentStep {
  final int order;
  final String text;
  const TreatmentStep({required this.order, required this.text});
}

class ProductOffer {
  final String name;
  final String unit;
  final int priceEgp;
  const ProductOffer({required this.name, required this.unit, required this.priceEgp});
}
