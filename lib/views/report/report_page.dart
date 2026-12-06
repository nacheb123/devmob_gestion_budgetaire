import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/transaction_provider.dart';
import '../../services/chart_service.dart';
import '../../widgets/bar_chart_widget.dart';
import '../../widgets/pie_chart_widget.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  // 'cat' = Catégories, 'evo' = Évolution
  String _tab = 'cat';
  // 'expense' | 'income'
  String _kind = 'expense';

  @override
  Widget build(BuildContext context) {
    final txs = context.watch<TransactionProvider>().transactions;

    final data = _kind == 'expense'
        ? ChartService.expenseByCategory(txs)
        : ChartService.incomeByCategory(txs);
    final monthly = ChartService.monthlyTotals(txs);
    final months = ChartService.lastMonths(monthly, 6);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rapports',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Row(
            children: [
              _chip('Catégories', _tab == 'cat', () => setState(() => _tab = 'cat')),
              const SizedBox(width: 8),
              _chip('Évolution', _tab == 'evo', () => setState(() => _tab = 'evo')),
            ],
          ),
          const SizedBox(height: 16),
          if (_tab == 'cat') ...[
            Row(
              children: [
                _chip('Dépenses', _kind == 'expense',
                    () => setState(() => _kind = 'expense')),
                const SizedBox(width: 8),
                _chip('Revenus', _kind == 'income',
                    () => setState(() => _kind = 'income')),
              ],
            ),
            const SizedBox(height: 12),
            _card(PieChartWidget(data: data)),
          ] else
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Revenus et dépenses par mois',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  BarChartWidget(totals: monthly, months: months),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _card(Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3E3DE)),
      ),
      child: child,
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    final primary = Theme.of(context).colorScheme.primary;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: primary,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.black87,
        fontWeight: FontWeight.w600,
      ),
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? primary : const Color(0xFFD5D5CF),
        ),
      ),
      onSelected: (_) => onTap(),
    );
  }
}