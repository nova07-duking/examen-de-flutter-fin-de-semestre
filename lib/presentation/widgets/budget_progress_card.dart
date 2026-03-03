import 'package:flutter/material.dart';
import '../../core/constants.dart';

class BudgetProgressCard extends StatelessWidget {
  final String categoryName;
  final double spent;
  final double limit;

  const BudgetProgressCard({
    super.key,
    required this.categoryName,
    required this.spent,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {

    double progress = (spent / limit).clamp(0.0, 1.0);
    bool isOverBudget = spent > limit;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(categoryName, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text("${spent.toStringAsFixed(0)} / ${limit.toStringAsFixed(0)} FCFA",
                  style: TextStyle(color: isOverBudget ? Colors.red : Colors.grey)),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[200],
            color: isOverBudget ? Colors.red : (progress > 0.8 ? Colors.orange : AppColors.primary),
            minHeight: 8,
            borderRadius: BorderRadius.circular(10),
          ),
          if (isOverBudget)
            const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text("Attention : Budget dépassé !",
                  style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.w500)),
            ),
        ],
      ),
    );
  }
}