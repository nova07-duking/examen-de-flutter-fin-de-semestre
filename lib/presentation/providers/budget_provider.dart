import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/repositories/budget_repository_impl.dart';
import '../../domain/entities/budget_entity.dart';

final budgetRepositoryProvider = Provider((ref) => BudgetRepositoryImpl());

/// Provider pour le mois actuellement sélectionné
final selectedMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, 1);
});

/// Provider pour la liste des budgets du mois sélectionné
final budgetListProvider = StateNotifierProvider<BudgetListNotifier, List<BudgetEntity>>((ref) {
  final repo = ref.watch(budgetRepositoryProvider);
  final month = ref.watch(selectedMonthProvider);
  return BudgetListNotifier(repo, month);
});

class BudgetListNotifier extends StateNotifier<List<BudgetEntity>> {
  final BudgetRepositoryImpl _repository;
  final DateTime _month;

  BudgetListNotifier(this._repository, this._month) : super([]) {
    refresh();
  }

  Future<void> refresh() async {
    state = await _repository.getBudgetsByMonth(_month);
  }

  Future<void> setBudget(String categoryId, double limitAmount) async {
    final budget = BudgetEntity(
      id: const Uuid().v4(),
      categoryId: categoryId,
      limitAmount: limitAmount,
      month: _month,
    );
    await _repository.setBudget(budget);
    await refresh();
  }

  Future<void> deleteBudget(String id) async {
    await _repository.deleteBudget(id);
    await refresh();
  }
}

/// Provider qui retourne le montant dépensé par catégorie pour le mois en cours
final categorySpendingProvider = FutureProvider.family<double, String>((ref, categoryId) async {
  final repo = ref.watch(budgetRepositoryProvider);
  final month = ref.watch(selectedMonthProvider);
  return repo.getSpentForCategory(categoryId, month);
});
