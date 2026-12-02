import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_palette.dart';
import '../../../widgets/finora_logo.dart';

/// Judul kecil di atas grup pengaturan.
class SettingsSectionTitle extends StatelessWidget {
  const SettingsSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xxs, bottom: AppSpacing.xs),
      child: Semantics(
        header: true,
        child: Text(
          title.toUpperCase(),
          style: context.text.labelSmall?.copyWith(letterSpacing: 1),
        ),
      ),
    );
  }
}

/// Kartu berisi beberapa baris pengaturan dengan pemisah tipis.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              const Divider(indent: 64, height: 1),
          ],
        ],
      ),
    );
  }
}

class _LeadingIcon extends StatelessWidget {
  const _LeadingIcon({required this.icon, this.destructive = false});

  final IconData icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: destructive ? palette.dangerSoft : palette.brandSoft,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(
        icon,
        size: 20,
        color: destructive ? palette.danger : context.colors.primary,
      ),
    );
  }
}

/// Baris pengaturan yang bisa diketuk.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: _LeadingIcon(icon: icon, destructive: destructive),
      title: Text(
        title,
        style: context.text.titleSmall?.copyWith(
          color: destructive ? context.palette.danger : null,
        ),
      ),
      subtitle: subtitle == null ? null : Text(subtitle!, style: context.text.bodySmall),
      trailing: trailing ??
          (onTap == null || destructive
              ? null
              : Icon(Icons.chevron_right_rounded, color: context.palette.textMuted)),
    );
  }
}

/// Baris pengaturan dengan sakelar.
class SettingsSwitchTile extends StatelessWidget {
  const SettingsSwitchTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      secondary: _LeadingIcon(icon: icon),
      title: Text(title, style: context.text.titleSmall),
      subtitle: subtitle == null ? null : Text(subtitle!, style: context.text.bodySmall),
    );
  }
}

/// Dialog "Tentang FINORA".
void showFinoraAbout(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const FinoraLogoMark(size: 56),
      title: const Text(AppStrings.appName, textAlign: TextAlign.center),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${AppStrings.taglineEn}\nVersi ${AppStrings.version}',
              textAlign: TextAlign.center,
              style: context.text.titleSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(AppStrings.appDescription, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Data tersimpan secara lokal di perangkat (SQLite). '
              'Zona waktu: Asia/Jakarta (WIB). Awal minggu: Senin.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(AppStrings.paymentDisclaimer, textAlign: TextAlign.center),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => showLicensePage(
            context: context,
            applicationName: AppStrings.appName,
            applicationVersion: AppStrings.version,
          ),
          child: const Text('Lisensi'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );
}
