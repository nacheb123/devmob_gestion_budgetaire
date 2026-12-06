import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/transaction_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import 'add_transaction_page.dart';

class TransactionListPage extends StatefulWidget {
  const TransactionListPage({super.key});

  @override
  State<TransactionListPage> createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage> {
  // 'all' | 'income' | 'expense'
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionProvider>();
    final catProvider = context.watch<CategoryProvider>();
    final scheme = Theme.of(context).colorScheme;

    final list = txProvider.transactions.where((t) {
      if (_filter == 'income') return t.isIncome;
      if (_filter == 'expense') return !t.isIncome;
      return true;
    }).toList();

    // Groupement par mois (la liste est déjà triée par date décroissante)
    final groups = <String, List<TransactionModel>>{};
    for (final t in list) {
      final key = DateFormat('MMMM yyyy', 'fr_FR').format(t.date);
      groups.putIfAbsent(key, () => []).add(t);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Transactions',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filled(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddTransactionPage()),
              ),
              icon: const Icon(Icons.add),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                _chip('Toutes', 'all'),
                const SizedBox(width: 8),
                _chip('Revenus', 'income'),
                const SizedBox(width: 8),
                _chip('Dépenses', 'expense'),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('Aucune transaction'))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      for (final entry in groups.entries) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                          child: Text(
                            entry.key,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        for (final t in entry.value)
                          _tile(context, t, catProvider, txProvider, scheme),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, String value) {
    final selected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: Theme.of(context).colorScheme.primary,
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.black87,
        fontWeight: FontWeight.w600,
      ),
      backgroundColor: Colors.white,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : const Color(0xFFD5D5CF),
        ),
      ),
      onSelected: (_) => setState(() => _filter = value),
    );
  }

  Widget _tile(
    BuildContext context,
    TransactionModel t,
    CategoryProvider catProvider,
    TransactionProvider txProvider,
    ColorScheme scheme,
  ) {
    final cat = catProvider.findById(t.categoryId);
    final color = t.isIncome ? const Color(0xFF0B7A5E) : const Color(0xFFC0392B);
    final sign = t.isIncome ? '+' : '-';
    final catColor = cat != null ? Color(cat.colorValue) : Colors.grey;

    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => txProvider.deleteTransaction(t.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE3E3DE)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: catColor.withValues(alpha: 0.15),
              child: Icon(
                t.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                color: catColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cat?.name ?? 'Catégorie supprimée',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${DateFormat('dd/MM/yyyy').format(t.date)}'
                    '${t.description.isNotEmpty ? ' • ${t.description}' : ''}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ],
              ),
            ),
            Text(
              '$sign${t.amount.toStringAsFixed(2)} DT',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}