import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../domain/usecases/get_category_stats.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionListProvider);
    final totals = ref.watch(totalsProvider);
    final categoriesAsync = ref.watch(categoryListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Statistiques",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Résumé ---
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    "Revenus",
                    "${totals['income']?.toStringAsFixed(0)} F",
                    AppColors.income,
                    Icons.arrow_upward,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    "Dépenses",
                    "${totals['expense']?.toStringAsFixed(0)} F",
                    AppColors.expense,
                    Icons.arrow_downward,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSummaryCard(
              "Solde net",
              "${totals['balance']?.toStringAsFixed(0)} FCFA",
              (totals['balance'] ?? 0) >= 0 ? AppColors.income : AppColors.expense,
              (totals['balance'] ?? 0) >= 0 ? Icons.trending_up : Icons.trending_down,
            ),
            const SizedBox(height: 25),

            // --- Graphique circulaire ---
            const Text("Répartition par catégorie",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark)),
            const SizedBox(height: 15),
            categoriesAsync.when(
              data: (categories) {
                final expenses = transactions.where((t) => t.type == 'expense').toList();
                if (expenses.isEmpty) {
                  return Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(
                      child: Text("Aucune dépense à analyser",
                          style: TextStyle(color: AppColors.textGrey)),
                    ),
                  );
                }
                final stats = calculateCategoryStats(transactions, categories);
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 200,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 3,
                            centerSpaceRadius: 45,
                            sections: stats.map((stat) {
                              final color = _parseColor(stat.category.color);
                              return PieChartSectionData(
                                color: color,
                                value: stat.amount,
                                title: '${stat.percentage.toStringAsFixed(0)}%',
                                radius: 55,
                                titleStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Légende
                      ...stats.map((stat) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: _parseColor(stat.category.color),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(stat.category.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w500)),
                                ),
                                Text(
                                  "${stat.amount.toStringAsFixed(0)} FCFA",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textGrey),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Text("Erreur: $e"),
            ),
            const SizedBox(height: 25),

            // --- Dernières transactions ---
            const Text("Historique récent",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark)),
            const SizedBox(height: 10),
            if (transactions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                    child: Text("Aucune transaction",
                        style: TextStyle(color: AppColors.textGrey))),
              )
            else
              ...transactions.take(10).map((tx) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: tx.type == 'expense'
                              ? AppColors.expense.withOpacity(0.1)
                              : AppColors.income.withOpacity(0.1),
                          child: Icon(
                            tx.type == 'expense'
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: tx.type == 'expense'
                                ? AppColors.expense
                                : AppColors.income,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx.note.isEmpty ? "Sans titre" : tx.note,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                DateFormat('dd MMM yyyy').format(tx.date),
                                style: const TextStyle(
                                    fontSize: 11, color: AppColors.textGrey),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          "${tx.type == 'expense' ? '-' : '+'} ${tx.amount.toStringAsFixed(0)} F",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: tx.type == 'expense'
                                ? AppColors.expense
                                : AppColors.income,
                          ),
                        ),
                      ],
                    ),
                  )),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
      String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.textGrey)),
                const SizedBox(height: 2),
                Text(value,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      hex = hex.replaceAll('#', '');
      if (hex.length == 6) hex = 'FF$hex';
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return AppColors.primary;
    }
  }
}
