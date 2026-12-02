/// Kontrak penyimpanan pengaturan (key-value).
abstract interface class SettingsRepository {
  Future<Map<String, String>> getAll();

  Future<void> set(String key, String value);

  Future<void> remove(String key);
}
