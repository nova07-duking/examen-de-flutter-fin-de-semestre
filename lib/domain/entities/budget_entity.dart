// lib/domain/entities/budget_entity.dart
class BudgetEntity {
  final String id;
  final String categoryId;
  final double limitAmount;
  final DateTime month;
  final String? userId;

  BudgetEntity({
    required this.id,
    required this.categoryId,
    required this.limitAmount,
    required this.month,
    this.userId,
  });

  // Logique métier : Calculer le pourcentage consommé
  double calculateUsage(double currentSpending) {
    if (limitAmount == 0) return 0;
    return (currentSpending / limitAmount) * 100;
  }
}