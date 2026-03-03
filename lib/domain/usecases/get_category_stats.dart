import '../entities/transaction_entity.dart';
import '../entities/category_entity.dart';

class CategoryStat {
  final CategoryEntity category; // On utilise l'entité
  final double amount;
  final double percentage;

  CategoryStat({required this.category, required this.amount, required this.percentage});
}

List<CategoryStat> calculateCategoryStats(
    List<TransactionEntity> transactions,
    List<CategoryEntity> categories) {

  final Map<String, double> totals = {};
  double totalExpense = 0;

  for (var tx in transactions.where((t) => t.type == 'expense')) {
    totals[tx.categoryId] = (totals[tx.categoryId] ?? 0) + tx.amount;
    totalExpense += tx.amount;
  }

  return totals.entries.map((e) {
    final category = categories.firstWhere(
          (cat) => cat.id == e.key,
      orElse: () => CategoryEntity(id: '0', name: 'Inconnu', icon: 'help', color: '#9E9E9E'),
    );

    return CategoryStat(
      category: category,
      amount: e.value,
      percentage: totalExpense > 0 ? (e.value / totalExpense) * 100 : 0,
    );
  }).toList();
}