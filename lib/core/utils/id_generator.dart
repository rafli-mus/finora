import 'dart:math';

/// Pembuat ID unik lokal (berbasis waktu + acak).
///
/// Format string sehingga mudah disinkronkan dengan backend (UUID/ULID)
/// di pengembangan berikutnya.
abstract final class IdGenerator {
  static final Random _random = Random();

  static String generate([String prefix = '']) {
    final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final rand = List.generate(6, (_) => _random.nextInt(36).toRadixString(36))
        .join();
    return '$prefix$time$rand';
  }
}
