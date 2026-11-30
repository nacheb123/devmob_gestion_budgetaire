import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import 'add_transaction_page.dart';

class TransactionListPage extends StatelessWidget {
  const TransactionListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionProvider>();
    final catProvider = context.watch<CategoryProvider>();
    final list = txProvider.transactions;

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: list.isEmpty
          ? const Center(child: Text('Aucune transaction. Ajoutez-en une ➕'))
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final t = list[i];
                final cat = catProvider.findById(t.categoryId);
                final color = t.isIncome ? Colors.green : Colors.red;
                final sign = t.isIncome ? '+' : '-';

                return Dismissible(
                  key: ValueKey(t.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => txProvider.deleteTransaction(t.id),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          cat != null ? Color(cat.colorValue) : Colors.grey,
                      child: Icon(
                        t.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(cat?.name ?? 'Catégorie supprimée'),
                    subtitle: Text(
                      '${DateFormat('dd/MM/yyyy').format(t.date)}'
                      '${t.description.isNotEmpty ? ' • ${t.description}' : ''}',
                    ),
                    trailing: Text(
                      '$sign${t.amount.toStringAsFixed(2)} DT',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddTransactionPage()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}