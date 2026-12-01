import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/transaction_provider.dart';
import '../../services/chart_service.dart';
import '../../widgets/bar_chart_widget.dart';
import '../../widgets/pie_chart_widget.dart';

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final txs = context.watch<TransactionProvider>().transactions;

    final expenses = ChartService.expenseByCategory(txs);
    final incomes = ChartService.incomeByCategory(txs);
    final monthly = ChartService.monthlyTotals(txs);
    final months = ChartService.lastMonths(monthly, 6);

    return Scaffold(
      appBar: AppBar(title: const Text('Rapports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Dépenses par catégorie',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          PieChartWidget(data: expenses),
          const SizedBox(height: 32),
          Text(
            'Revenus par catégorie',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          PieChartWidget(data: incomes),
          const SizedBox(height: 32),
          Text(
            'Évolution mensuelle (6 derniers mois)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          BarChartWidget(totals: monthly, months: months),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}