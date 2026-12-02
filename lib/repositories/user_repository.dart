import '../models/user_profile.dart';

/// Kontrak penyimpanan profil pengguna.
abstract interface class UserRepository {
  Future<UserProfile?> findById(String id);

  Future<UserProfile?> findByEmail(String email);

  Future<void> create(UserProfile user);

  Future<void> update(UserProfile user);
}
