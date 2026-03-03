import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../domain/usecases/get_category_stats.dart';

class ExpenseChart extends StatelessWidget {
  final List<CategoryStat> stats;

  const ExpenseChart({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.3,
      child: PieChart(
        PieChartData(
          sectionsSpace: 3,
          centerSpaceRadius: 40,
          sections: stats.map((stat) {
            return PieChartSectionData(
              color: _parseColor(stat.category.color),
              value: stat.amount,
              title: '${stat.percentage.toStringAsFixed(0)}%',
              radius: 50,
              titleStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  /// Parse la couleur hexadécimale de CategoryEntity
  Color _parseColor(String hex) {
    try {
      hex = hex.replaceAll('#', '');
      if (hex.length == 6) hex = 'FF$hex';
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return Colors.blueGrey;
    }
  }
}