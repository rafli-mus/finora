import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';
import '../core/constants/category_icons.dart';
import '../core/theme/app_palette.dart';
import '../core/utils/validators.dart';
import '../models/category_model.dart';
import '../models/transaction_type.dart';
import '../providers/category_provider.dart';
import 'app_input_field.dart';
import 'category_avatar.dart';
import 'feedback.dart';
import 'primary_button.dart';

/// Membuka bottom sheet untuk menambah ([existing] `null`) atau mengubah
/// kategori. Mengembalikan kategori yang tersimpan, atau `null` jika batal.
Future<CategoryModel?> showCategoryEditorSheet(
  BuildContext context, {
  required TransactionType type,
  CategoryModel? existing,
}) {
  return showModalBottomSheet<CategoryModel>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _CategoryEditor(type: type, existing: existing),
  );
}

class _CategoryEditor extends ConsumerStatefulWidget {
  const _CategoryEditor({required this.type, this.existing});

  final TransactionType type;
  final CategoryModel? existing;

  @override
  ConsumerState<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends ConsumerState<_CategoryEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.existing?.name ?? '');
  late String _icon = widget.existing?.iconKey ?? 'category';
  late int _color =
      widget.existing?.colorValue ?? AppColors.categoryPalette[1].toARGB32();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  CategoryModel get _preview => CategoryModel(
        id: widget.existing?.id ?? 'preview',
        name: _name.text.isEmpty ? 'Kategori baru' : _name.text,
        type: widget.type,
        iconKey: _icon,
        colorValue: _color,
        isDefault: false,
        sortOrder: 0,
      );

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _name.text.trim();
    final all = ref.read(categoriesByTypeProvider(widget.type));
    final duplicate = all.any((c) =>
        c.id != widget.existing?.id &&
        c.name.toLowerCase() == name.toLowerCase());
    if (duplicate) {
      showAppSnackBar(context, 'Nama kategori sudah dipakai',
          type: FeedbackType.error);
      return;
    }
    setState(() => _saving = true);
    final notifier = ref.read(categoriesProvider.notifier);
    final CategoryModel result;
    final existing = widget.existing;
    if (existing == null) {
      result = await notifier.add(
        name: name,
        type: widget.type,
        iconKey: _icon,
        colorValue: _color,
      );
    } else {
      result = existing.copyWith(name: name, iconKey: _icon, colorValue: _color);
      await notifier.edit(result);
    }
    if (!mounted) return;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  CategoryAvatar(category: _preview, size: 48),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      isEdit
                          ? 'Ubah kategori'
                          : 'Kategori ${widget.type.label.toLowerCase()} baru',
                      style: context.text.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppInputField(
                label: 'Nama kategori',
                controller: _name,
                hint: 'Contoh: Arisan, Kopi Susu, Ngojek',
                maxLength: 30,
                textCapitalization: TextCapitalization.words,
                validator: Validators.categoryName,
                onChanged: (_) => setState(() {}),
                autofocus: !isEdit,
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Ikon', style: context.text.labelMedium),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final entry in CategoryIcons.all.entries)
                    _SelectableCircle(
                      selected: entry.key == _icon,
                      tooltip: entry.key,
                      onTap: () => setState(() => _icon = entry.key),
                      child: Icon(entry.value, size: 20),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Warna', style: context.text.labelMedium),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final c in AppColors.categoryPalette)
                    _SelectableCircle(
                      selected: c.toARGB32() == _color,
                      tooltip: 'Warna',
                      fill: c,
                      onTap: () => setState(() => _color = c.toARGB32()),
                      child: c.toARGB32() == _color
                          ? const Icon(Icons.check_rounded,
                              size: 18, color: Colors.white)
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: isEdit ? 'Simpan Perubahan' : 'Tambah Kategori',
                isLoading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectableCircle extends StatelessWidget {
  const _SelectableCircle({
    required this.selected,
    required this.onTap,
    required this.child,
    required this.tooltip,
    this.fill,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final String tooltip;
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final primary = context.colors.primary;
    return Semantics(
      selected: selected,
      button: true,
      label: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fill ?? (selected ? context.palette.brandSoft : null),
            border: Border.all(
              color: selected ? primary : context.palette.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: IconTheme(
            data: IconThemeData(
              color: selected ? primary : context.palette.textMuted,
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
