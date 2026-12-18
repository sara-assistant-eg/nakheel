import 'diagnosis_engine.dart';
import 'local_engine.dart';
import 'plantnet_engine.dart';

/// لو فيه مفتاح Pl@ntNet وقت البناء بيستخدمه، غير كده المحرك المحلي.
/// النسخة اللي بتتبني في الريبو مفيهاش مفتاح → محلي دايمًا.
DiagnosisEngine buildDiagnosisEngine() {
  const key = String.fromEnvironment('NAKHEEL_PLANTNET_KEY');
  if (key.isEmpty) return const LocalHeuristicEngine();
  return const PlantNetEngine(apiKey: key);
}
