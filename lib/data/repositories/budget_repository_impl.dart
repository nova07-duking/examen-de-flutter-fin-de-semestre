import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/local/database_service.dart';
import '../models/budget_model.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  final dbService = DatabaseService.instance;

  @override
  Future<List<BudgetEntity>> getBudgetsByMonth(DateTime month) async {
    final db = await dbService.database;
    final monthStr = '${month.year}-${month.month.toString().padLeft(2, '0')}-01';
    final result = await db.query(
      'budgets',
      where: 'month = ?',
      whereArgs: [monthStr],
    );
    return result.map((map) => BudgetModel.fromMap(map)).toList();
  }

  @override
  Future<BudgetEntity?> getBudgetForCategory(String categoryId, DateTime month) async {
    final db = await dbService.database;
    final monthStr = '${month.year}-${month.month.toString().padLeft(2, '0')}-01';
    final result = await db.query(
      'budgets',
      where: 'category_id = ? AND month = ?',
      whereArgs: [categoryId, monthStr],
    );
    if (result.isEmpty) return null;
    return BudgetModel.fromMap(result.first);
  }

  @override
  Future<void> setBudget(BudgetEntity budget) async {
    final db = await dbService.database;
    final model = BudgetModel(
      id: budget.id,
      categoryId: budget.categoryId,
      limitAmount: budget.limitAmount,
      month: budget.month,
      userId: budget.userId,
    );

    // Upsert: update si existe, sinon insert
    final monthStr = '${budget.month.year}-${budget.month.month.toString().padLeft(2, '0')}-01';
    final existing = await db.query(
      'budgets',
      where: 'category_id = ? AND month = ?',
      whereArgs: [budget.categoryId, monthStr],
    );

    if (existing.isNotEmpty) {
      await db.update(
        'budgets',
        model.toMap(),
        where: 'category_id = ? AND month = ?',
        whereArgs: [budget.categoryId, monthStr],
      );
    } else {
      await db.insert('budgets', model.toMap());
    }
  }

  @override
  Future<void> deleteBudget(String id) async {
    final db = await dbService.database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  /// Récupère le total dépensé pour une catégorie ce mois-ci
  Future<double> getSpentForCategory(String categoryId, DateTime month) async {
    final db = await dbService.database;
    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

    final result = await db.rawQuery(
      "SELECT COALESCE(SUM(amount), 0) as total FROM transactions "
      "WHERE category_id = ? AND type = 'expense' AND date BETWEEN ? AND ?",
      [categoryId, startOfMonth.toIso8601String(), endOfMonth.toIso8601String()],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }
}
