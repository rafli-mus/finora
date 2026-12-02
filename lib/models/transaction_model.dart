import '../core/utils/date_utils.dart';
import 'payment_method.dart';
import 'transaction_type.dart';

/// Satu catatan transaksi keuangan.
///
/// Nominal disimpan sebagai bilangan bulat Rupiah ([int]) agar tidak ada
/// galat pembulatan seperti pada `double`.
class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.paymentMethod,
    required this.date,
    required this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final TransactionType type;
  final int amount;
  final String categoryId;
  final PaymentMethod paymentMethod;

  /// Tanggal transaksi (tanpa jam), waktu Asia/Jakarta.
  final DateTime date;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isIncome => type.isIncome;
  bool get isExpense => type.isExpense;

  /// Nilai bertanda: positif untuk pemasukan, negatif untuk pengeluaran.
  int get signedAmount => isIncome ? amount : -amount;

  TransactionModel copyWith({
    TransactionType? type,
    int? amount,
    String? categoryId,
    PaymentMethod? paymentMethod,
    DateTime? date,
    String? note,
    DateTime? updatedAt,
  }) {
    return TransactionModel(
      id: id,
      userId: userId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'type': type.dbValue,
        'amount': amount,
        'category_id': categoryId,
        'payment_method': paymentMethod.dbValue,
        'date': DateUtilsId.toDbDate(date),
        'note': note,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory TransactionModel.fromMap(Map<String, Object?> map) {
    return TransactionModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      type: TransactionType.fromDb(map['type'] as String),
      amount: (map['amount'] as num).toInt(),
      categoryId: map['category_id'] as String,
      paymentMethod: PaymentMethod.fromDb(map['payment_method'] as String?),
      date: DateUtilsId.fromDbDate(map['date'] as String),
      note: (map['note'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TransactionModel &&
      other.id == id &&
      other.type == type &&
      other.amount == amount &&
      other.categoryId == categoryId &&
      other.paymentMethod == paymentMethod &&
      other.date == date &&
      other.note == note &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      Object.hash(id, type, amount, categoryId, paymentMethod, date, note, updatedAt);

  @override
  String toString() =>
      'TransactionModel($id, ${type.dbValue}, $amount, $categoryId, $date)';
}
