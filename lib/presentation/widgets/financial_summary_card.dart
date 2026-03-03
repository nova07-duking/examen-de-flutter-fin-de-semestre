import 'package:flutter/material.dart';

class FinancialSummaryCard extends StatelessWidget {
  final double totalIncome;
  final double totalExpense;

  const FinancialSummaryCard({
    super.key,
    required this.totalIncome,
    required this.totalExpense,
  });

  @override
  Widget build(BuildContext context) {
    double savingsRate = totalIncome > 0 ? ((totalIncome - totalExpense) / totalIncome) * 100 : 0;
    bool isHealthy = savingsRate > 20;

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isHealthy ? Colors.green[50] : Colors.red[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isHealthy ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isHealthy ? Icons.check_circle : Icons.warning_rounded,
                color: isHealthy ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 10),
              Text(
                isHealthy ? "Bonne santé financière" : "Attention au budget",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isHealthy ? Colors.green[900] : Colors.red[900],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStat("Économisé", "${(totalIncome - totalExpense).toStringAsFixed(0)} F"),
              _buildStat("Taux d'épargne", "${savingsRate.toStringAsFixed(1)}%"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }
}