import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/auth_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_filter_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/animations/fade_slide_in.dart';
import '../../widgets/feedback.dart';
import '../../widgets/user_avatar.dart';
import '../auth/widgets/occupation_selector.dart';
import 'widgets/change_password_sheet.dart';
import 'widgets/settings_tile.dart';

/// Profil pengguna, preferensi singkat, dan keluar.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Keluar dari akun?',
      message: 'Data tetap tersimpan di perangkat ini. Kamu bisa masuk '
          'kembali kapan saja.',
      confirmLabel: AppStrings.logout,
      icon: Icons.logout_rounded,
    );
    if (!ok || !context.mounted) return;
    final navigator = Navigator.of(context);
    await ref.read(authProvider.notifier).logout();
    ref.read(mainTabProvider.notifier).select(MainTabNotifier.home);
    ref.read(transactionFilterProvider.notifier).reset();
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final settings = ref.watch(settingsProvider);
    final txCount = ref.watch(transactionsProvider).value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.navProfile),
        actions: [
          IconButton(
            tooltip: AppStrings.settings,
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xs,
          AppSpacing.page,
          AppSpacing.xxl,
        ),
        children: [
          FadeSlideIn(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    UserAvatar(user: user, size: 84),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      user?.name ?? '-',
                      textAlign: TextAlign.center,
                      style: context.text.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.email ?? '-',
                      textAlign: TextAlign.center,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.palette.textMuted,
                      ),
                    ),
                    if (user != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Chip(
                        avatar: Icon(
                          OccupationSelector.iconOf(user.occupation),
                          size: 16,
                        ),
                        label: Text(user.occupation.label),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: _Stat(
                            value: '$txCount',
                            label: 'Transaksi',
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          color: context.palette.border,
                        ),
                        Expanded(
                          child: _Stat(
                            value: user == null
                                ? '-'
                                : DateFormatterId.shortDate(user.createdAt),
                            label: 'Bergabung',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.editProfile),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text(AppStrings.editProfile),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SettingsSectionTitle('Akun'),
          SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.person_outline_rounded,
                title: AppStrings.editProfile,
                subtitle: 'Nama, status, dan warna avatar',
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.editProfile),
              ),
              SettingsTile(
                icon: Icons.lock_outline_rounded,
                title: 'Ubah kata sandi',
                subtitle: 'Perbarui kata sandi akun lokal',
                onTap: () => showChangePasswordSheet(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const SettingsSectionTitle('Preferensi'),
          SettingsGroup(
            children: [
              SettingsSwitchTile(
                icon: Icons.dark_mode_outlined,
                title: 'Mode gelap',
                subtitle: 'Tersimpan otomatis',
                value: settings.isDarkMode,
                onChanged: (v) =>
                    ref.read(settingsProvider.notifier).setDarkMode(v),
              ),
              SettingsSwitchTile(
                icon: Icons.notifications_none_rounded,
                title: 'Notifikasi',
                subtitle: 'Peringatan anggaran di dalam aplikasi',
                value: settings.notificationsEnabled,
                onChanged: (v) => ref
                    .read(settingsProvider.notifier)
                    .setNotificationsEnabled(v),
              ),
              SettingsTile(
                icon: Icons.category_outlined,
                title: AppStrings.manageCategories,
                subtitle: 'Tambah atau ubah kategori',
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.categories),
              ),
              SettingsTile(
                icon: Icons.settings_outlined,
                title: 'Pengaturan lainnya',
                subtitle: 'Data, ambang peringatan, tentang aplikasi',
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.settings),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const SettingsSectionTitle('Informasi'),
          SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.info_outline_rounded,
                title: 'Tentang ${AppStrings.appName}',
                subtitle: 'Versi ${AppStrings.version}',
                onTap: () => showFinoraAbout(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.logout_rounded,
                title: AppStrings.logout,
                destructive: true,
                onTap: () => _logout(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: context.text.titleMedium),
        Text(label, style: context.text.bodySmall),
      ],
    );
  }
}
