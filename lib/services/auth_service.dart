import '../core/constants/app_colors.dart';
import '../core/utils/id_generator.dart';
import '../core/utils/password_hasher.dart';
import '../models/user_profile.dart';
import '../repositories/user_repository.dart';

/// Hasil proses autentikasi.
class AuthResult {
  const AuthResult.success(this.user) : error = null;
  const AuthResult.failure(this.error) : user = null;

  final UserProfile? user;
  final String? error;

  bool get isSuccess => user != null;
}

/// Autentikasi **lokal** (offline) untuk versi awal FINORA.
///
/// Akun disimpan di SQLite dengan kata sandi yang di-hash. Saat backend
/// tersedia, kelas ini dapat diganti dengan implementasi yang memanggil API.
class AuthService {
  AuthService(this._users, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final UserRepository _users;
  final DateTime Function() _now;

  Future<AuthResult> login(String email, String password) async {
    final user = await _users.findByEmail(email);
    if (user == null) {
      return const AuthResult.failure('Email belum terdaftar');
    }
    if (!PasswordHasher.verify(password, user.salt, user.passwordHash)) {
      return const AuthResult.failure('Kata sandi salah');
    }
    return AuthResult.success(user);
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required UserOccupation occupation,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await _users.findByEmail(normalizedEmail);
    if (existing != null) {
      return const AuthResult.failure('Email sudah terdaftar. Silakan masuk.');
    }
    final salt = PasswordHasher.generateSalt();
    final palette = AppColors.avatarPalette;
    final user = UserProfile(
      id: IdGenerator.generate('usr_'),
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: PasswordHasher.hash(password, salt),
      salt: salt,
      occupation: occupation,
      avatarColor:
          palette[normalizedEmail.length % palette.length].toARGB32(),
      createdAt: _now(),
    );
    await _users.create(user);
    return AuthResult.success(user);
  }

  /// Mengganti kata sandi setelah memverifikasi kata sandi lama.
  Future<AuthResult> changePassword(
    UserProfile user, {
    required String oldPassword,
    required String newPassword,
  }) async {
    if (!PasswordHasher.verify(oldPassword, user.salt, user.passwordHash)) {
      return const AuthResult.failure('Kata sandi lama salah');
    }
    final salt = PasswordHasher.generateSalt();
    final updated = user.copyWith(
      salt: salt,
      passwordHash: PasswordHasher.hash(newPassword, salt),
    );
    await _users.update(updated);
    return AuthResult.success(updated);
  }
}
