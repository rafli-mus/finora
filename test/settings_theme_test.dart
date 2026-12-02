import 'package:finora/core/theme/app_theme.dart';
import 'package:finora/models/app_settings.dart';
import 'package:finora/providers/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fakes.dart';

void main() {
  group('Pergantian tema', () {
    test('mode gelap tersimpan ke penyimpanan', () async {
      final env = TestEnv();
      addTearDown(env.dispose);

      expect(env.container.read(settingsProvider).isDarkMode, isFalse);
      await env.container.read(settingsProvider.notifier).setDarkMode(true);
      expect(env.container.read(settingsProvider).isDarkMode, isTrue);
      expect(env.settingsRepo.values[AppSettings.kDarkMode], 'true');

      await env.container.read(settingsProvider.notifier).toggleDarkMode();
      expect(env.container.read(settingsProvider).isDarkMode, isFalse);
      expect(env.settingsRepo.values[AppSettings.kDarkMode], 'false');
    });

    test('preferensi dibaca kembali saat aplikasi dibuka ulang', () {
      final restored = AppSettings.fromMap({
        AppSettings.kDarkMode: 'true',
        AppSettings.kOnboardingDone: 'true',
        AppSettings.kBudgetThreshold: '90',
        AppSettings.kNotifications: 'false',
      });
      expect(restored.isDarkMode, isTrue);
      expect(restored.onboardingDone, isTrue);
      expect(restored.budgetAlertThreshold, 90);
      expect(restored.notificationsEnabled, isFalse);
      expect(restored.sessionUserId, isNull);
    });

    test('nilai tidak dikenal kembali ke bawaan', () {
      final s = AppSettings.fromMap({AppSettings.kBudgetThreshold: '55'});
      expect(s.budgetAlertThreshold, 80);
      expect(s.isDarkMode, isFalse);
      expect(s.notificationsEnabled, isTrue);
    });

    test('tema terang & gelap memakai warna FINORA', () {
      final light = AppTheme.light();
      final dark = AppTheme.dark();
      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);
      expect(light.colorScheme.primary, const Color(0xFF123C32));
      expect(light.scaffoldBackgroundColor, const Color(0xFFF7F8F3));
      expect(light.useMaterial3, isTrue);
    });

    testWidgets('MaterialApp berganti tema saat pengaturan berubah',
        (tester) async {
      final env = TestEnv();
      addTearDown(env.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: env.container,
          child: Consumer(
            builder: (context, ref, _) {
              final dark = ref.watch(settingsProvider).isDarkMode;
              return MaterialApp(
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                home: Builder(
                  builder: (context) =>
                      Text(Theme.of(context).brightness.name),
                ),
              );
            },
          ),
        ),
      );
      expect(find.text('light'), findsOneWidget);

      await env.container.read(settingsProvider.notifier).setDarkMode(true);
      await tester.pumpAndSettle();
      expect(find.text('dark'), findsOneWidget);
    });
  });
}
