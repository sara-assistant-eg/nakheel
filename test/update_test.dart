import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nakheel/services/update/update_service.dart';

void main() {
  test('a newer version in version.json produces an update', () async {
    final client = MockClient((req) async => http.Response('{"version":"0.4.0"}', 200));
    final update = await UpdateService(client: client).check('0.3.0');
    expect(update, isNotNull);
    expect(update!.version, '0.4.0');
  });

  test('the same version produces no update', () async {
    final client = MockClient((req) async => http.Response('{"version":"0.3.0"}', 200));
    expect(await UpdateService(client: client).check('0.3.0'), isNull);
  });

  test('a failed check is silent', () async {
    final client = MockClient((req) async => http.Response('nope', 500));
    expect(await UpdateService(client: client).check('0.3.0'), isNull);
  });
}
