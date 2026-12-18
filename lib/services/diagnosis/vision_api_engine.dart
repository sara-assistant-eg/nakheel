import '../../models/diagnosis.dart';
import 'diagnosis_engine.dart';

/// **مكان مفتاح الـ API** — السكة اللي هيتحط فيها الذكاء الاصطناعي الحقيقي.
///
/// المفتاح بيتقرا وقت البناء:
///   flutter build apk --release --dart-define=NAKHEEL_VISION_KEY=xxxx
///
/// لو المفتاح فاضي (زي كل بناء اتبنى لحد دلوقتي) التطبيق بيستخدم
/// LocalHeuristicEngine، والشاشة بتقول إن التشخيص محلي.
///
/// التنفيذ هنا **ناقص عن قصد**: مفيش نداء شبكة مكتوب. لما يبقى فيه مزوّد
/// ومفتاح، الفكرة إن الـ analyze يبعت الصورة للسيرفر (Node/Express) والسيرفر
/// هو اللي يكلّم مزوّد الرؤية — المفتاح عمره ما يبقى جوه التطبيق.
class VisionApiEngine implements DiagnosisEngine {
  const VisionApiEngine({required this.apiKey, this.baseUrl = 'https://example.invalid'});

  final String apiKey;
  final String baseUrl;

  @override
  String get label => 'محرك رؤية عبر API';

  @override
  bool get isLocalOnly => false;

  @override
  Future<EngineResult> analyze({required String imagePath}) async {
    // TODO(seam): ارفع الصورة على baseUrl/diagnose مع هيدر Authorization،
    // وحوّل الرد لـ Diagnosis. مفيش تنفيذ لحد ما يبقى فيه مزوّد ومفتاح.
    throw const DiagnosisEngineException(
      'محرك الرؤية مش متنفّذ في النسخة دي — شيل المفتاح من البناء أو استخدم المحرك المحلي',
    );
  }
}
