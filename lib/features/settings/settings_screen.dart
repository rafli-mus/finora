import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../models/app_settings.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/feedback.dart';
import '../profile/widgets/settings_tile.dart';

/// Pengaturan aplikasi: tampilan, notifikasi, data, dan informasi.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _loadDemo(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Isi data demo?',
      message: 'Transaksi & anggaran contoh untuk 3 bulan terakhir akan '
          'ditambahkan ke akunmu. ${AppStrings.demoDataNotice}',
      confirmLabel: 'Isi data demo',
      destructive: false,
      icon: Icons.auto_awesome_outlined,
    );
    if (!ok || !context.mounted) return;
    await ref.read(transactionsProvider.notifier).loadDemoData();
    if (context.mounted) showAppSnackBar(context, 'Data demo berhasil ditambahkan');
  }

  Future<void> _clearAll(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus semua data?',
      message: 'Seluruh transaksi dan anggaran di akun ini akan dihapus '
          'permanen dari perangkat. Kategori & profil tetap tersimpan.',
      confirmLabel: 'Hapus semua',
      icon: Icons.delete_forever_outlined,
    );
    if (!ok || !context.mounted) return;
    await ref.read(transactionsProvider.notifier).clearAll();
    if (context.mounted) {
      showAppSnackBar(context, 'Semua transaksi & anggaran dihapus',
          type: FeedbackType.info);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xs,
          AppSpacing.page,
          AppSpacing.xxl,
        ),
        children: [
          const SettingsSectionTitle('Tampilan'),
          SettingsGroup(
            children: [
              SettingsSwitchTile(
                icon: Icons.dark_mode_outlined,
                title: 'Mode gelap',
                subtitle: settings.isDarkMode
                    ? 'Aktif — nyaman di malam hari'
                    : 'Nonaktif — tampilan terang',
                value: settings.isDarkMode,
                onChanged: notifier.setDarkMode,
              ),
              SettingsSwitchTile(
                icon: Icons.visibility_off_outlined,
                title: 'Sembunyikan saldo',
                subtitle: 'Samarkan nominal di Beranda',
                value: settings.hideBalance,
                onChanged: notifier.setHideBalance,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const SettingsSectionTitle('Notifikasi'),
          SettingsGroup(
            children: [
              SettingsSwitchTile(
                icon: Icons.notifications_none_rounded,
                title: 'Peringatan anggaran',
                subtitle: 'Tampilkan peringatan saat anggaran hampir habis',
                value: settings.notificationsEnabled,
                onChanged: notifier.setNotificationsEnabled,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ambang "hampir habis"', style: context.text.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      'Status anggaran berubah menjadi kuning setelah '
                      'pemakaian mencapai persentase ini.',
                      style: context.text.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<int>(
                        showSelectedIcon: false,
                        segments: [
                          for (final t in AppSettings.thresholdOptions)
                            ButtonSegment(value: t, label: Text('$t%')),
                        ],
                        selected: {settings.budgetAlertThreshold},
                        onSelectionChanged: (s) =>
                            notifier.setBudgetAlertThreshold(s.first),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const SettingsSectionTitle('Data'),
          SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.category_outlined,
                title: AppStrings.manageCategories,
                subtitle: 'Tambah, ubah nama, ikon, dan warna',
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.categories),
              ),
              SettingsTile(
                icon: Icons.auto_awesome_outlined,
                title: 'Isi data demo',
                subtitle: 'Contoh transaksi untuk mencoba fitur',
                onTap: () => _loadDemo(context, ref),
              ),
              SettingsTile(
                icon: Icons.delete_sweep_outlined,
                title: 'Hapus semua transaksi & anggaran',
                destructive: true,
                onTap: () => _clearAll(context, ref),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const SettingsSectionTitle('Wilayah'),
          const SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.language_rounded,
                title: 'Bahasa',
                subtitle: 'Bahasa Indonesia',
              ),
              SettingsTile(
                icon: Icons.payments_outlined,
                title: 'Mata uang',
                subtitle: 'Rupiah (IDR) — contoh Rp5.250.000',
              ),
              SettingsTile(
                icon: Icons.schedule_rounded,
                title: 'Zona waktu',
                subtitle: 'Asia/Jakarta (WIB, UTC+7) · Awal minggu Senin',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const SettingsSectionTitle('Tentang'),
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
          const SizedBox(height: AppSpacing.md),
          Text(
            AppStrings.paymentDisclaimer,
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(
              color: context.palette.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
