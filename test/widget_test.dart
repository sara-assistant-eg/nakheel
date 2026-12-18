import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:nakheel/main.dart';
import 'package:nakheel/models/diagnosis_record.dart';
import 'package:nakheel/models/diagnosis.dart';
import 'package:nakheel/screens/auth/welcome_screen.dart';
import 'package:nakheel/screens/diagnosis_screen.dart';
import 'package:nakheel/screens/order_screen.dart';
import 'package:nakheel/models/diagnosis.dart';
import 'package:nakheel/services/auth/key_value_store.dart';
import 'package:nakheel/services/diagnosis/diagnosis_engine.dart';
import 'package:nakheel/services/auth/local_auth_repository.dart';
import 'package:nakheel/services/storage/nakheel_store.dart';
import 'store_host.dart';

String makePng({int r = 120, int g = 90, int b = 40, int size = 64}) {
  final image = img.Image(width: size, height: size);
  img.fill(image, color: img.ColorRgb8(r, g, b));
  final file = File('${Directory.systemTemp.path}/nakheel_test_${r}_$g.png');
  file.writeAsBytesSync(img.encodePng(image));
  return file.path;
}

DiagnosisRecord fakeRecord(String path) => DiagnosisRecord(
      diagnosis: const Diagnosis(
        id: 'diag-test',
        palmId: '',
        diseaseName: 'سوسة النخيل الحمراء',
        diseaseNameLatin: 'Rhynchophorus ferrugineus',
        severity: 'إصابة مبكرة',
        confidence: 0.81,
        confirmedByExpert: false,
        expertName: 'مشتل البستان',
        symptoms: ['نشارة خشب'],
        plan: [TreatmentStep(order: 1, text: 'اقطع السعف')],
        product: ProductOffer(name: 'محلول حقن النخيل', unit: '1 لتر', priceEgp: 340),
      ),
      imagePath: path,
      engineLabel: 'محرك محلي',
      localOnly: true,
      at: DateTime(2026, 12, 18, 9, 41),
    );

/// محرك ثابت للاختبار — المحرك الحقيقي متغطّي في engine_test.dart
/// على صورة حقيقية على الديسك.
class StubEngine implements DiagnosisEngine {
  @override
  String get label => 'محرك محلي (اختبار)';

  @override
  bool get isLocalOnly => true;

  @override
  Future<EngineResult> analyze({required String imagePath}) async => const EngineResult(
        engineLabel: 'محرك محلي (اختبار)',
        localOnly: true,
        diagnosis: Diagnosis(
        id: 'diag-stub',
        palmId: '',
        diseaseName: 'سوسة النخيل الحمراء',
        diseaseNameLatin: 'Rhynchophorus ferrugineus',
        severity: 'إصابة مبكرة',
        confidence: 0.86,
        confirmedByExpert: false,
        expertName: 'مشتل البستان',
        symptoms: ['نشارة خشب'],
        plan: [TreatmentStep(order: 1, text: 'اقطع السعف')],
        product: ProductOffer(name: 'محلول حقن النخيل', unit: '1 لتر', priceEgp: 340),
      );
}

/// محرك ثابت للاختبار — المحرك الحقيقي متغطّي في engine_test.dart
/// على صورة حقيقية على الديسك.
class StubEngine implements DiagnosisEngine {
  @override
  String get label => 'محرك محلي (اختبار)';

  @override
  bool get isLocalOnly => true;

  @override
  Future<EngineResult> analyze({required String imagePath}) async => const EngineResult(
        engineLabel: 'محرك محلي (اختبار)',
        localOnly: true,
        diagnosis: Diagnosis(
        id: 'diag-stub',
        palmId: '',
        diseaseName: 'سوسة النخيل الحمراء',
        diseaseNameLatin: 'Rhynchophorus ferrugineus',
        severity: 'إصابة مبكرة',
        confidence: 0.86,
        confirmedByExpert: false,
        expertName: 'مشتل البستان',
        symptoms: ['نشارة خشب'],
        plan: [TreatmentStep(order: 1, text: 'اقطع السعف')],
          product: ProductOffer(name: 'محلول حقن النخيل', unit: '1 لتر', priceEgp: 340),
        ),
      );
}

Future<NakheelStore> seededStore() async {
  final store = NakheelStore(InMemoryKeyValueStore());
  await store.load();
  return store;
}

void main() {
  testWidgets('without a session the app opens on the welcome screen', (tester) async {
    final repo = LocalAuthRepository(InMemoryKeyValueStore());
    await tester.pumpWidget(NakheelApp(repository: repo, store: await seededStore()));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('اعمل حساب جديد'), findsOneWidget);
    expect(find.text('ديمو'), findsOneWidget);
  });

  testWidgets('with a saved session the app opens on home', (tester) async {
    final store = InMemoryKeyValueStore();
    final repo = LocalAuthRepository(store);
    await repo.signUp(
      name: 'محمد عبد الله',
      email: 'a@b.com',
      phone: '01114938410',
      job: 'مزارع',
      address: 'أسوان',
      password: 'secret123',
    );
    await tester.pumpWidget(NakheelApp(repository: repo, store: await seededStore()));
    await tester.pumpAndSettle();
    expect(find.text('افحص نخلة'), findsOneWidget);
    expect(find.text('محمد عبد الله'), findsOneWidget);
  });

  testWidgets('diagnosis screen runs the local engine on a real image file', (tester) async {
    final path = makePng();
    final store = await seededStore();
    await tester.pumpWidget(MaterialApp(
      home: NakheelStoreHost(store: store, child: DiagnosisScreen(imagePath: path)),
    ));
    await tester.pump();
    await tester.pump();
    await tester.pump();
    // المحرك بيقرا ملف من الديسك، فلازم وقت حقيقي يمشي
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 600)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // مفيش pumpAndSettle هنا: سبينر التحميل بيلف للأبد لو النتيجة اتأخرت
    expect(store.diagnoses, hasLength(1));
    expect(find.textContaining('سوسة النخيل'), findsWidgets);
  });

  testWidgets('confirming an order persists it in the store', (tester) async {
    final path = makePng();
    final store = await seededStore();
    await tester.pumpWidget(MaterialApp(
      home: NakheelStoreHost(store: store, child: OrderScreen(record: fakeRecord(path))),
    ));
    await tester.pumpAndSettle();
    expect(find.text('تأكيد الطلب'), findsOneWidget);
    await tester.tap(find.text('أكّد الطلب'));
    await tester.pumpAndSettle();
    expect(store.orders, hasLength(1));
    expect(store.orders.first.total, 340 + 150 + 25);
  });
}
