/// عميل الـ API — هيكل بس، مش متوصّل بأي سيرفر.
///
/// التصميم: الموبايل يبعت الصورة للسيرفر (Node/Express)، والسيرفر هو اللي
/// بيكلّم خدمة الذكاء الاصطناعي. مفتاح الخدمة عمره ما يبقى جوه التطبيق.
class ApiClient {
  ApiClient({required this.baseUrl});

  final String baseUrl;

  /// TODO: رفع الصورة وإرجاع Diagnosis.
  Future<Map<String, dynamic>> diagnose({required String imagePath, String? palmId}) {
    throw UnimplementedError('لم يُبنَ بعد — التطبيق تصميم فقط.');
  }

  /// TODO: إنشاء طلب توصيل.
  Future<Map<String, dynamic>> createOrder({required String diagnosisId, required int quantity}) {
    throw UnimplementedError('لم يُبنَ بعد — التطبيق تصميم فقط.');
  }
}
