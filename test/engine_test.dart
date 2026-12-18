import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:nakheel/services/diagnosis/local_engine.dart';

String png(int r, int g, int b) {
  final image = img.Image(width: 80, height: 80);
  img.fill(image, color: img.ColorRgb8(r, g, b));
  final f = File('${Directory.systemTemp.path}/n_${r}_${g}_${b}.png');
  f.writeAsBytesSync(img.encodePng(image));
  return f.path;
}

void main() {
  test('brown image maps to the weevil case', () async {
    final r = await const LocalHeuristicEngine().analyze(imagePath: png(120, 90, 40));
    expect(r.diagnosis.diseaseName, contains('سوسة'));
    expect(r.diagnosis.confidence, greaterThan(0.5));
    expect(r.localOnly, isTrue);
  });

  test('green image maps to the healthy case', () async {
    final r = await const LocalHeuristicEngine().analyze(imagePath: png(40, 140, 60));
    expect(r.diagnosis.severity, 'سليمة');
  });

  test('missing file throws a readable error', () async {
    await expectLater(
      const LocalHeuristicEngine().analyze(imagePath: '/tmp/does_not_exist_xyz.png'),
      throwsA(isA<Exception>()),
    );
  });
}
