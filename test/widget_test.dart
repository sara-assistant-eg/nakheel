import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nakheel/main.dart';
import 'package:nakheel/screens/diagnosis_screen.dart';
import 'package:nakheel/screens/order_screen.dart';

void main() {
  testWidgets('home screen builds and opens camera', (tester) async {
    await tester.pumpWidget(const NakheelApp());
    await tester.pumpAndSettle();
    expect(find.text('افحص نخلة'), findsOneWidget);
    await tester.tap(find.text('افتح الكاميرا'));
    await tester.pumpAndSettle();
    expect(find.text('فحص نخلة'), findsOneWidget);
  });

  testWidgets('diagnosis screen builds', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DiagnosisScreen()));
    await tester.pumpAndSettle();
    expect(find.text('سوسة النخيل الحمراء'), findsOneWidget);
    expect(find.text('اطلب العلاج'), findsOneWidget);
  });

  testWidgets('order screen builds with correct total', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OrderScreen()));
    await tester.pumpAndSettle();
    expect(find.text('تأكيد الطلب'), findsOneWidget);
    expect(find.text('515 ج.م'), findsWidgets);
  });
}
