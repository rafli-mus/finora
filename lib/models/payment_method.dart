/// Metode pembayaran yang umum di Indonesia.
///
/// Hanya digunakan untuk **pencatatan**. FINORA tidak melakukan pembayaran
/// sungguhan dan tidak terhubung ke layanan pembayaran mana pun.
enum PaymentMethod {
  cash('cash', 'Tunai', 'cash'),
  bankTransfer('bank_transfer', 'Transfer Bank', 'bank'),
  qris('qris', 'QRIS', 'qr'),
  gopay('gopay', 'GoPay', 'ewallet'),
  ovo('ovo', 'OVO', 'ewallet'),
  dana('dana', 'DANA', 'ewallet'),
  shopeePay('shopeepay', 'ShopeePay', 'ewallet'),
  debitCard('debit_card', 'Kartu Debit', 'card'),
  creditCard('credit_card', 'Kartu Kredit', 'card');

  const PaymentMethod(this.dbValue, this.label, this.group);

  final String dbValue;
  final String label;

  /// Kelompok ikon: cash, bank, qr, ewallet, card.
  final String group;

  static PaymentMethod fromDb(String? value) => PaymentMethod.values.firstWhere(
        (m) => m.dbValue == value,
        orElse: () => PaymentMethod.cash,
      );
}
