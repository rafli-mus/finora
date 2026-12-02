import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_settings.dart';
import '../repositories/settings_repository.dart';
import 'core_providers.dart';

/// Preferensi aplikasi. Perubahan langsung diterapkan ke UI lalu disimpan
/// ke database sehingga tetap ada setelah aplikasi ditutup.
final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<AppSettings> {
  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  /// Satu kontrol untuk berganti tema terang/gelap.
  Future<void> setDarkMode(bool value) async {
    state = state.copyWith(isDarkMode: value);
    await _repo.set(AppSettings.kDarkMode, '$value');
  }

  Future<void> toggleDarkMode() => setDarkMode(!state.isDarkMode);

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingDone: true);
    await _repo.set(AppSettings.kOnboardingDone, 'true');
  }

  Future<void> setSession(String? userId) async {
    if (userId == null) {
      state = state.copyWith(clearSession: true);
      await _repo.remove(AppSettings.kSessionUserId);
    } else {
      state = state.copyWith(sessionUserId: userId);
      await _repo.set(AppSettings.kSessionUserId, userId);
    }
  }

  Future<void> setNotificationsEnabled(bool value) async {
    state = state.copyWith(notificationsEnabled: value);
    await _repo.set(AppSettings.kNotifications, '$value');
  }

  Future<void> setBudgetAlertThreshold(int percent) async {
    state = state.copyWith(budgetAlertThreshold: percent);
    await _repo.set(AppSettings.kBudgetThreshold, '$percent');
  }

  Future<void> setHideBalance(bool value) async {
    state = state.copyWith(hideBalance: value);
    await _repo.set(AppSettings.kHideBalance, '$value');
  }
}
