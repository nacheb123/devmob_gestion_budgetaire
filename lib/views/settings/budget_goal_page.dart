import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/budget_goal.dart';
import '../../models/category.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';

class BudgetGoalPage extends StatelessWidget {
  const BudgetGoalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final budget = context.watch<BudgetProvider>();
    final categories = context.watch<CategoryProvider>();
    final txs = context.watch<TransactionProvider>().transactions;

    final month = BudgetProvider.monthKey(DateTime.now());
    final goals = budget.goalsForMonth(month);

    return Scaffold(
      appBar: AppBar(title: Text('Objectifs du mois ($month)')),
      body: goals.isEmpty
          ? const Center(child: Text('Aucun objectif. Ajoutez-en un ➕'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: goals.length,
              itemBuilder: (context, i) {
                final g = goals[i];
                final cat = categories.findById(g.categoryId);
                final spent = BudgetProvider.spentInCategory(
                  txs,
                  g.categoryId,
                  month,
                );
                final exceeded = BudgetProvider.isLimitExceeded(spent, g.limit);
                final progress =
                    g.limit > 0 ? (spent / g.limit).clamp(0.0, 1.0) : 0.0;
                final color = exceeded ? Colors.red : Colors.green;

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                cat?.name ?? 'Catégorie supprimée',
                                style:
                                    Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => budget.deleteGoal(g.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: progress,
                          color: color,
                          minHeight: 8,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${spent.toStringAsFixed(2)} / '
                          '${g.limit.toStringAsFixed(2)} DT',
                        ),
                        if (exceeded)
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Text(
                              '⚠️ Plafond atteint ou dépassé !',
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, month),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context, String month) {
    final expenseCats = context.read<CategoryProvider>().expenseCategories;

    if (expenseCats.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Créez d\'abord une catégorie de dépense.'),
        ),
      );
      return;
    }

    Category? selected;
    final limitController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Nouvel objectif'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Category>(
                    initialValue: selected,
                    decoration: const InputDecoration(
                      labelText: 'Catégorie',
                      border: OutlineInputBorder(),
                    ),
                    items: expenseCats
                        .map((c) =>
                            DropdownMenuItem(value: c, child: Text(c.name)))
                        .toList(),
                    onChanged: (c) => setState(() => selected = c),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: limitController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Plafond (DT)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Annuler'),
                ),
                FilledButton(
                  onPressed: () async {
                    final limit = double.tryParse(
                      limitController.text.trim().replaceAll(',', '.'),
                    );
                    if (selected == null || limit == null || limit <= 0) {
                      return;
                    }
                    await context.read<BudgetProvider>().setGoal(
                          BudgetGoal(
                            id: '',
                            categoryId: selected!.id,
                            month: month,
                            limit: limit,
                          ),
                        );
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: const Text('Enregistrer'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}