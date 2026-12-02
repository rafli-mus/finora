import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Hash kata sandi untuk akun **lokal** (SHA-256 + salt acak).
///
/// Cukup untuk login offline di perangkat. Saat backend tersedia,
/// autentikasi sebaiknya dipindahkan ke server (mis. OAuth/JWT) dan
/// kata sandi tidak lagi disimpan di perangkat.
abstract final class PasswordHasher {
  static String generateSalt([int length = 16]) {
    final random = Random.secure();
    final bytes = List<int>.generate(length, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hash(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }

  static bool verify(String password, String salt, String expectedHash) =>
      hash(password, salt) == expectedHash;
}
