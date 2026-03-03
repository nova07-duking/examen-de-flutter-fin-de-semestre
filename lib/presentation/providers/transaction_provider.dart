import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/entities/transaction_entity.dart';

// Le fournisseur du repository
final transactionRepositoryProvider = Provider((ref) => TransactionRepositoryImpl());

// Le StateNotifier qui gère la liste des transactions dans l'UI
final transactionListProvider = StateNotifierProvider<TransactionListNotifier, List<TransactionEntity>>((ref) {
  return TransactionListNotifier(ref.watch(transactionRepositoryProvider));
});

class TransactionListNotifier extends StateNotifier<List<TransactionEntity>> {
  final TransactionRepositoryImpl _repository;

  TransactionListNotifier(this._repository) : super([]) {
    refresh();
  }

  Future<void> refresh() async {
    state = await _repository.getAllTransactions();
  }

  Future<void> add(TransactionEntity transaction) async {
    await _repository.addTransaction(transaction);
    await refresh();
  }

  Future<void> update(TransactionEntity transaction) async {
    await _repository.updateTransaction(transaction);
    await refresh();
  }

  Future<void> delete(String id) async {
    await _repository.deleteTransaction(id);
    await refresh();
  }
}

// Provider calculant les totaux à partir de la liste actuelle
final totalsProvider = Provider<Map<String, double>>((ref) {
  final transactions = ref.watch(transactionListProvider);
  double income = 0;
  double expense = 0;

  for (var tx in transactions) {
    if (tx.type == 'income') {
      income += tx.amount;
    } else {
      expense += tx.amount;
    }
  }

  return {'income': income, 'expense': expense, 'balance': income - expense};
});