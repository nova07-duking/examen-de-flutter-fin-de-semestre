// lib/domain/entities/transaction_entity.dart
class TransactionEntity {
  final String id;
  final double amount;
  final DateTime date;
  final String note;
  final String type; // 'income' ou 'expense'
  final String categoryId;

  TransactionEntity({
    required this.id,
    required this.amount,
    required this.date,
    required this.note,
    required this.type,
    required this.categoryId,
  });
}