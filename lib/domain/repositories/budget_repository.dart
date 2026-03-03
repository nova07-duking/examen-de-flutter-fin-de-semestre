import '../entities/budget_entity.dart';

abstract class BudgetRepository {
  Future<List<BudgetEntity>> getBudgetsByMonth(DateTime month);
  Future<BudgetEntity?> getBudgetForCategory(String categoryId, DateTime month);
  Future<void> setBudget(BudgetEntity budget);
  Future<void> deleteBudget(String id);
}
