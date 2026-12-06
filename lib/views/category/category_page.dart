import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import 'create_category_page.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<CategoryProvider>();
    final txs = context.watch<TransactionProvider>().transactions;

    // Total par catégorie
    final totals = <String, double>{};
    for (final t in txs) {
      totals[t.categoryId] = (totals[t.categoryId] ?? 0) + t.amount;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Catégories',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filled(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CreateCategoryPage()),
              ),
              icon: const Icon(Icons.add),
            ),
          ),
        ],
      ),
      body: cats.categories.isEmpty
          ? const Center(child: Text('Aucune catégorie. Ajoutez-en une ➕'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                _section('DÉPENSES'),
                for (final c in cats.expenseCategories)
                  _tile(context, c, totals[c.id] ?? 0),
                _section('REVENUS'),
                for (final c in cats.incomeCategories)
                  _tile(context, c, totals[c.id] ?? 0),
              ],
            ),
    );
  }

  Widget _section(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.grey.shade600,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, Category c, double total) {
    final color = Color(c.colorValue);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3E3DE)),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 6, backgroundColor: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              c.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          Text(
            '${total.toStringAsFixed(0)} DT',
            style: TextStyle(color: Colors.grey.shade700),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => showDialog(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Supprimer la catégorie ?'),
                content: Text('« ${c.name} » sera supprimée.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('Annuler'),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(100, 44),
                    ),
                    onPressed: () {
                      context.read<CategoryProvider>().deleteCategory(c.id);
                      Navigator.of(dialogContext).pop();
                    },
                    child: const Text('Supprimer'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}