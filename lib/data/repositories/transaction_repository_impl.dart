import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/local/database_service.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final dbService = DatabaseService.instance;

  @override
  Future<void> addTransaction(TransactionEntity transaction) async {
    final db = await dbService.database;
    final model = TransactionModel(
      id: transaction.id,
      amount: transaction.amount,
      date: transaction.date,
      note: transaction.note,
      type: transaction.type,
      categoryId: transaction.categoryId,
    );
    await db.insert('transactions', model.toMap());
  }

  @override
  Future<List<TransactionEntity>> getAllTransactions() async {
    final db = await dbService.database;
    final result = await db.query('transactions', orderBy: 'date DESC');
    return result.map((map) => TransactionModel.fromMap(map)).toList();
  }

  @override
  Future<void> deleteTransaction(String id) async {
    final db = await dbService.database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> updateTransaction(TransactionEntity transaction) async {
    final db = await dbService.database;
    final model = TransactionModel(
      id: transaction.id,
      amount: transaction.amount,
      date: transaction.date,
      note: transaction.note,
      type: transaction.type,
      categoryId: transaction.categoryId,
    );
    await db.update(
      'transactions',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  @override
  Future<double> getTotalIncome() async {
    final db = await dbService.database;
    final result = await db.rawQuery(
      "SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE type = 'income'",
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  @override
  Future<double> getTotalExpense() async {
    final db = await dbService.database;
    final result = await db.rawQuery(
      "SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE type = 'expense'",
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }
}