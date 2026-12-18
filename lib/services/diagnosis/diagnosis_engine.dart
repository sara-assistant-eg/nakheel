import '../../models/diagnosis.dart';

/// نتيجة محرك: التشخيص + مين ولّده فعلاً (مهم لو حصل fallback).
class EngineResult {
  const EngineResult({
    required this.diagnosis,
    required this.engineLabel,
    required this.localOnly,
  });

  final Diagnosis diagnosis;
  final String engineLabel;
  final bool localOnly;
}

/// واجهة محرك التشخيص. أي محرك (محلي أو API) لازم يمشي على نفس العقد.
abstract class DiagnosisEngine {
  String get label;
  bool get isLocalOnly;
  Future<EngineResult> analyze({required String imagePath});
}

class DiagnosisEngineException implements Exception {
  const DiagnosisEngineException(this.message);
  final String message;
  @override
  String toString() => message;
}
