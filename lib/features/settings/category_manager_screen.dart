import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../models/category_model.dart';
import '../../models/transaction_type.dart';
import '../../providers/category_provider.dart';
import '../../widgets/category_avatar.dart';
import '../../widgets/category_editor_sheet.dart';
import '../../widgets/feedback.dart';
import '../../widgets/states.dart';

/// Kelola kategori pemasukan & pengeluaran.
class CategoryManagerScreen extends ConsumerStatefulWidget {
  const CategoryManagerScreen({super.key});

  @override
  ConsumerState<CategoryManagerScreen> createState() =>
      _CategoryManagerScreenState();
}

class _CategoryManagerScreenState extends ConsumerState<CategoryManagerScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  TransactionType get _currentType =>
      _tabs.index == 0 ? TransactionType.expense : TransactionType.income;

  Future<void> _add() async {
    final created = await showCategoryEditorSheet(context, type: _currentType);
    if (created != null && mounted) {
      showAppSnackBar(context, 'Kategori "${created.name}" ditambahkan');
    }
  }

  Future<void> _edit(CategoryModel c) async {
    final updated =
        await showCategoryEditorSheet(context, type: c.type, existing: c);
    if (updated != null && mounted) {
      showAppSnackBar(context, 'Kategori diperbarui');
    }
  }

  Future<void> _delete(CategoryModel c) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus kategori "${c.name}"?',
      message: 'Transaksi di kategori ini akan dipindahkan ke "Lainnya" dan '
          'anggarannya dihapus.',
    );
    if (!ok || !mounted) return;
    await ref.read(categoriesProvider.notifier).remove(c);
    if (mounted) showAppSnackBar(context, 'Kategori dihapus');
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.manageCategories),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: AppStrings.expense),
            Tab(text: AppStrings.income),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-category',
        onPressed: _add,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Kategori'),
      ),
      body: categoriesAsync.when(
        loading: () => const LoadingState(),
        error: (e, _) =>
            ErrorState(onRetry: () => ref.invalidate(categoriesProvider)),
        data: (all) => TabBarView(
          controller: _tabs,
          children: [
            for (final type in [TransactionType.expense, TransactionType.income])
              _CategoryList(
                categories: all.where((c) => c.type == type).toList(),
                onEdit: _edit,
                onDelete: _delete,
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  const _CategoryList({
    required this.categories,
    required this.onEdit,
    required this.onDelete,
  });

  final List<CategoryModel> categories;
  final ValueChanged<CategoryModel> onEdit;
  final ValueChanged<CategoryModel> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        120,
      ),
      itemCount: categories.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (context, i) {
        final c = categories[i];
        return Card(
          child: ListTile(
            onTap: () => onEdit(c),
            leading: CategoryAvatar(category: c, size: 40),
            title: Text(c.name, style: context.text.titleSmall),
            subtitle: Text(
              c.isDefault ? 'Kategori bawaan' : 'Kategori buatanmu',
              style: context.text.bodySmall,
            ),
            trailing: c.isDefault
                ? Icon(Icons.edit_outlined, color: context.palette.textMuted)
                : IconButton(
                    tooltip: 'Hapus kategori',
                    onPressed: () => onDelete(c),
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: context.palette.danger,
                    ),
                  ),
          ),
        );
      },
    );
  }
}
