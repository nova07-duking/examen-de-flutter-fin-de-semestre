import '../../domain/entities/transaction_entity.dart';

class TransactionModel extends TransactionEntity {
  TransactionModel({
    required super.id,
    required super.amount,
    required super.date,
    required super.note,
    required super.type,
    required super.categoryId,
  });

  // Convertit un résultat SQLite (Map) en Objet Dart
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      note: map['note'] ?? '',
      type: map['type'],
      categoryId: map['category_id'],
    );
  }

  // Convertit l'Objet Dart en Map pour SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'date': date.toIso8601String(),
      'note': note,
      'type': type,
      'category_id': categoryId,
    };
  }
}