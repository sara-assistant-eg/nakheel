import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// PBKDF2-HMAC-SHA256.
///
/// بنخزّن الباسورد كـ `pbkdf2$iterations$salt$hash` — مش بنخزّن كلمة السر نفسها
/// في أي مكان، لا على الجهاز ولا في الذاكرة بعد التسجيل.
class PasswordHash {
  static const int iterations = 20000;
  static const int saltBytes = 16;
  static const int keyBytes = 32;

  static String create(String password) {
    final salt = _randomBytes(saltBytes);
    final key = _pbkdf2(utf8.encode(password), salt, iterations, keyBytes);
    return 'pbkdf2\$$iterations\$${base64Encode(salt)}\$${base64Encode(key)}';
  }

  static bool verify(String password, String stored) {
    final parts = stored.split('\$');
    if (parts.length != 4 || parts[0] != 'pbkdf2') return false;
    final iter = int.tryParse(parts[1]);
    if (iter == null || iter <= 0) return false;
    final salt = base64Decode(parts[2]);
    final expected = base64Decode(parts[3]);
    final actual = _pbkdf2(utf8.encode(password), salt, iter, expected.length);
    return _constantTimeEquals(expected, actual);
  }

  static Uint8List _randomBytes(int n) {
    final rnd = Random.secure();
    final out = Uint8List(n);
    for (var i = 0; i < n; i++) {
      out[i] = rnd.nextInt(256);
    }
    return out;
  }

  static Uint8List _pbkdf2(List<int> password, List<int> salt, int iterations, int length) {
    final hmac = Hmac(sha256, password);
    final out = BytesBuilder();
    final blockCount = (length / 32).ceil();
    for (var block = 1; block <= blockCount; block++) {
      final blockIndex = Uint8List(4)..buffer.asByteData().setUint32(0, block);
      var u = Uint8List.fromList(hmac.convert([...salt, ...blockIndex]).bytes);
      final t = Uint8List.fromList(u);
      for (var i = 1; i < iterations; i++) {
        u = Uint8List.fromList(hmac.convert(u).bytes);
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      out.add(t);
    }
    return Uint8List.fromList(out.toBytes().sublist(0, length));
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
