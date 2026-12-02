import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import 'core_providers.dart';
import 'settings_provider.dart';

/// Pengguna yang sedang masuk (`null` jika belum masuk).
final authProvider =
    NotifierProvider<AuthNotifier, UserProfile?>(AuthNotifier.new);

/// ID pengguna aktif, dipakai provider data lain.
final currentUserIdProvider =
    Provider<String?>((ref) => ref.watch(authProvider.select((u) => u?.id)));

class AuthNotifier extends Notifier<UserProfile?> {
  AuthService get _auth => ref.read(authServiceProvider);

  @override
  UserProfile? build() => ref.watch(initialUserProvider);

  /// Mengembalikan pesan kesalahan, atau `null` jika berhasil.
  Future<String?> login(String email, String password) async {
    final result = await _auth.login(email, password);
    if (!result.isSuccess) return result.error;
    await _startSession(result.user!);
    return null;
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required UserOccupation occupation,
  }) async {
    final result = await _auth.register(
      name: name,
      email: email,
      password: password,
      occupation: occupation,
    );
    if (!result.isSuccess) return result.error;
    await _startSession(result.user!);
    return null;
  }

  Future<void> _startSession(UserProfile user) async {
    await ref.read(settingsProvider.notifier).setSession(user.id);
    state = user;
  }

  Future<void> logout() async {
    await ref.read(settingsProvider.notifier).setSession(null);
    state = null;
  }

  Future<void> updateProfile({
    required String name,
    required UserOccupation occupation,
    required int avatarColor,
  }) async {
    final current = state;
    if (current == null) return;
    final updated = current.copyWith(
      name: name.trim(),
      occupation: occupation,
      avatarColor: avatarColor,
    );
    await ref.read(userRepositoryProvider).update(updated);
    state = updated;
  }

  Future<String?> changePassword(String oldPassword, String newPassword) async {
    final current = state;
    if (current == null) return 'Sesi berakhir. Silakan masuk kembali.';
    final result = await _auth.changePassword(
      current,
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
    if (!result.isSuccess) return result.error;
    state = result.user;
    return null;
  }
}
