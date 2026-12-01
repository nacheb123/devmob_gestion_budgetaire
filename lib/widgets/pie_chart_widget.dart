import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/category_provider.dart';

class PieChartWidget extends StatelessWidget {
  // categoryId -> montant
  final Map<String, double> data;

  const PieChartWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<CategoryProvider>();
    final total = data.values.fold(0.0, (a, b) => a + b);

    if (data.isEmpty || total == 0) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('Aucune donnée')),
      );
    }

    final entries = data.entries.toList();

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: entries.map((e) {
                final cat = cats.findById(e.key);
                final percent = e.value / total * 100;
                return PieChartSectionData(
                  value: e.value,
                  color: cat != null ? Color(cat.colorValue) : Colors.grey,
                  title: '${percent.toStringAsFixed(0)}%',
                  radius: 70,
                  titleStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: entries.map((e) {
            final cat = cats.findById(e.key);
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 6,
                  backgroundColor:
                      cat != null ? Color(cat.colorValue) : Colors.grey,
                ),
                const SizedBox(width: 6),
                Text(
                  '${cat?.name ?? 'Supprimée'}: ${e.value.toStringAsFixed(2)} DT',
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}