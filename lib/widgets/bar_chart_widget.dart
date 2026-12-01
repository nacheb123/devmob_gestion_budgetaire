import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class BarChartWidget extends StatelessWidget {
  // "yyyy-MM" -> [revenus, dépenses]
  final Map<String, List<double>> totals;
  final List<String> months;

  const BarChartWidget({
    super.key,
    required this.totals,
    required this.months,
  });

  @override
  Widget build(BuildContext context) {
    if (months.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('Aucune donnée')),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 240,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: const FlGridData(drawVerticalLine: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: true, reservedSize: 44),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final i = value.toInt();
                      if (i < 0 || i >= months.length) {
                        return const SizedBox();
                      }
                      // "2026-12" -> "12/26"
                      final p = months[i].split('-');
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '${p[1]}/${p[0].substring(2)}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: List.generate(months.length, (i) {
                final v = totals[months[i]]!;
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: v[0],
                      color: Colors.green,
                      width: 12,
                    ),
                    BarChartRodData(
                      toY: v[1],
                      color: Colors.red,
                      width: 12,
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(radius: 6, backgroundColor: Colors.green),
            SizedBox(width: 6),
            Text('Revenus'),
            SizedBox(width: 20),
            CircleAvatar(radius: 6, backgroundColor: Colors.red),
            SizedBox(width: 6),
            Text('Dépenses'),
          ],
        ),
      ],
    );
  }
}