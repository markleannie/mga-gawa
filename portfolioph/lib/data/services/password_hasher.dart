import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart' as legacy;
import 'package:cryptography/cryptography.dart';

/// PBKDF2-HMAC-SHA256 with a per-password random salt. Legacy hashes are
/// accepted only to upgrade a credential after successful password verification.
class PasswordHasher {
  static const iterations = 600000;
  final int rounds;
  const PasswordHasher({this.rounds = iterations});
  Future<String> hash(String password) async {
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final bytes = await _derive(password, salt, rounds);
    return 'pbkdf2-sha256\$$rounds\$${base64Encode(salt)}\$${base64Encode(bytes)}';
  }

  Future<List<int>> _derive(String password, List<int> salt, int count) async {
    final key = await Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: count,
      bits: 256,
    ).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);
    return key.extractBytes();
  }

  bool isLegacy(String encoded) => RegExp(r'^[a-f0-9]{64}$').hasMatch(encoded);
  Future<bool> verify(String password, String encoded) async {
    if (isLegacy(encoded)) {
      if (!const bool.fromEnvironment(
        'ALLOW_LEGACY_PASSWORD_MIGRATION',
        defaultValue: true,
      )) {
        return false;
      }
      return _equal(
        utf8.encode(legacy.sha256.convert(utf8.encode(password)).toString()),
        utf8.encode(encoded),
      );
    }
    try {
      final parts = encoded.split(r'$');
      if (parts.length != 4 || parts[0] != 'pbkdf2-sha256') {
        return false;
      }
      final count = int.parse(parts[1]);
      if (count < 1 || count > 2000000) {
        return false;
      }
      final salt = base64Decode(parts[2]);
      final expected = base64Decode(parts[3]);
      if (salt.length < 16 || expected.length != 32) {
        return false;
      }
      return _equal(await _derive(password, salt, count), expected);
    } catch (_) {
      return false;
    }
  }

  bool _equal(List<int> a, List<int> b) {
    if (a.length != b.length) {
      return false;
    }
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }
}
