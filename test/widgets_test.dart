import 'package:finora/core/theme/app_theme.dart';
import 'package:finora/models/category_model.dart';
import 'package:finora/models/transaction_type.dart';
import 'package:finora/widgets/balance_card.dart';
import 'package:finora/widgets/states.dart';
import 'package:finora/widgets/transaction_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fakes.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
    );

void main() {
  testWidgets('BalanceCard menampilkan saldo dalam Rupiah & bisa disembunyikan',
      (tester) async {
    var hidden = false;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => _wrap(
          BalanceCard(
            balance: 5250000,
            monthNet: 1485000,
            savingRate: 0.99,
            hidden: hidden,
            onToggleHidden: () => setState(() => hidden = !hidden),
          ),
        ),
      ),
    );
    expect(find.text('Rp5.250.000'), findsOneWidget);
    expect(find.text('+Rp1.485.000'), findsOneWidget);

    await tester.tap(find.byTooltip('Sembunyikan saldo'));
    await tester.pumpAndSettle();
    expect(find.text('Rp5.250.000'), findsNothing);
  });

  testWidgets('TransactionItem menampilkan catatan, kategori, dan nominal',
      (tester) async {
    const category = CategoryModel(
      id: 'exp_makanan',
      name: 'Makanan & Minuman',
      type: TransactionType.expense,
      iconKey: 'restaurant',
      colorValue: 0xFFEA580C,
      isDefault: true,
      sortOrder: 0,
    );
    await tester.pumpWidget(_wrap(TransactionItem(
      transaction: tx(
        id: '1',
        type: TransactionType.expense,
        amount: 15000,
        date: DateTime(2026, 11, 13),
        note: 'Makan di warung',
      ),
      category: category,
    )));
    expect(find.text('Makan di warung'), findsOneWidget);
    expect(find.text('-Rp15.000'), findsOneWidget);
    expect(find.textContaining('Makanan & Minuman'), findsOneWidget);
  });

  testWidgets('EmptyState menampilkan aksi', (tester) async {
    var tapped = false;
    await tester.pumpWidget(_wrap(EmptyState(
      title: 'Belum ada transaksi',
      message: 'Catat transaksi pertamamu',
      actionLabel: 'Tambah Transaksi',
      onAction: () => tapped = true,
    )));
    await tester.tap(find.text('Tambah Transaksi'));
    expect(tapped, isTrue);
  });
}
