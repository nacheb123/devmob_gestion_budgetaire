import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import '../transaction/transaction_list_page.dart';

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({super.key});

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionProvider>();
    final catProvider = context.watch<CategoryProvider>();
    final recent = txProvider.transactions.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Transactions récentes',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const TransactionListPage(),
                ),
              ),
              child: const Text('Tout voir'),
            ),
          ],
        ),
        if (recent.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: Text('Aucune transaction')),
          )
        else
          ...recent.map((t) {
            final cat = catProvider.findById(t.categoryId);
            final color = t.isIncome ? Colors.green : Colors.red;
            final sign = t.isIncome ? '+' : '-';
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor:
                    cat != null ? Color(cat.colorValue) : Colors.grey,
                child: Icon(
                  t.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                  color: Colors.white,
                ),
              ),
              title: Text(cat?.name ?? 'Catégorie supprimée'),
              subtitle: Text(DateFormat('dd/MM/yyyy').format(t.date)),
              trailing: Text(
                '$sign${t.amount.toStringAsFixed(2)} DT',
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            );
          }),
      ],
    );
  }
}