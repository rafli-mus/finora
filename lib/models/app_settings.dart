/// Preferensi aplikasi yang disimpan di tabel `settings` (key-value).
class AppSettings {
  const AppSettings({
    this.isDarkMode = false,
    this.onboardingDone = false,
    this.sessionUserId,
    this.notificationsEnabled = true,
    this.budgetAlertThreshold = 80,
    this.hideBalance = false,
  });

  /// Kunci penyimpanan.
  static const String kDarkMode = 'dark_mode';
  static const String kOnboardingDone = 'onboarding_done';
  static const String kSessionUserId = 'session_user_id';
  static const String kNotifications = 'notifications_enabled';
  static const String kBudgetThreshold = 'budget_alert_threshold';
  static const String kHideBalance = 'hide_balance';

  /// Pilihan ambang peringatan anggaran (persen).
  static const List<int> thresholdOptions = [70, 80, 90];

  final bool isDarkMode;
  final bool onboardingDone;
  final String? sessionUserId;

  /// Notifikasi dalam aplikasi (peringatan anggaran saat mencatat
  /// pengeluaran & banner di Beranda).
  final bool notificationsEnabled;

  /// Persentase penggunaan anggaran yang dianggap "hampir habis".
  final int budgetAlertThreshold;

  /// Sembunyikan nominal saldo di Beranda.
  final bool hideBalance;

  AppSettings copyWith({
    bool? isDarkMode,
    bool? onboardingDone,
    String? sessionUserId,
    bool clearSession = false,
    bool? notificationsEnabled,
    int? budgetAlertThreshold,
    bool? hideBalance,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      sessionUserId: clearSession ? null : (sessionUserId ?? this.sessionUserId),
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      budgetAlertThreshold: budgetAlertThreshold ?? this.budgetAlertThreshold,
      hideBalance: hideBalance ?? this.hideBalance,
    );
  }

  factory AppSettings.fromMap(Map<String, String> map) {
    final threshold = int.tryParse(map[kBudgetThreshold] ?? '') ?? 80;
    final session = map[kSessionUserId];
    return AppSettings(
      isDarkMode: map[kDarkMode] == 'true',
      onboardingDone: map[kOnboardingDone] == 'true',
      sessionUserId: (session == null || session.isEmpty) ? null : session,
      notificationsEnabled: map[kNotifications] != 'false',
      budgetAlertThreshold:
          thresholdOptions.contains(threshold) ? threshold : 80,
      hideBalance: map[kHideBalance] == 'true',
    );
  }
}
