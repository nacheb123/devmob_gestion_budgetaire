import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/budget_goal.dart';
import '../../models/category.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';

class BudgetGoalPage extends StatelessWidget {
  const BudgetGoalPage({super.key});

  static const _green = Color(0xFF0B7A5E);
  static const _red = Color(0xFFC0392B);

  @override
  Widget build(BuildContext context) {
    final budget = context.watch<BudgetProvider>();
    final categories = context.watch<CategoryProvider>();
    final txs = context.watch<TransactionProvider>().transactions;

    final now = DateTime.now();
    final month = BudgetProvider.monthKey(now);
    final goals = budget.goalsForMonth(month);

    String monthLabel;
    try {
      monthLabel = DateFormat('MMMM yyyy', 'fr_FR').format(now);
    } catch (_) {
      monthLabel = month;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Objectifs',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filled(
              onPressed: () => _showAddDialog(context, month),
              icon: const Icon(Icons.add),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text(
              monthLabel,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (goals.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 60),
              child: Center(child: Text('Aucun objectif. Ajoutez-en un ➕')),
            ),
          for (final g in goals)
            _goalCard(context, g, categories, txs, month),
        ],
      ),
    );
  }

  Widget _goalCard(
    BuildContext context,
    BudgetGoal g,
    CategoryProvider categories,
    List txs,
    String month,
  ) {
    final cat = categories.findById(g.categoryId);
    final spent = BudgetProvider.spentInCategory(
      List.from(txs),
      g.categoryId,
      month,
    );
    final exceeded = BudgetProvider.isLimitExceeded(spent, g.limit);
    final progress = g.limit > 0 ? (spent / g.limit).clamp(0.0, 1.0) : 0.0;
    final color = exceeded ? _red : _green;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3E3DE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  cat?.name ?? 'Catégorie supprimée',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                exceeded
                    ? 'Dépassé : ${spent.toStringAsFixed(0)} / ${g.limit.toStringAsFixed(0)} DT'
                    : '${spent.toStringAsFixed(0)} / ${g.limit.toStringAsFixed(0)} DT',
                style: TextStyle(
                  color: exceeded ? _red : Colors.grey.shade700,
                  fontWeight: exceeded ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                onPressed: () => _confirmDelete(context, g, cat?.name ?? ''),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: color,
                backgroundColor: const Color(0xFFE6E6E1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, BudgetGoal g, String name) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Supprimer l'objectif ?"),
        content: Text('Objectif « $name » sera supprimé.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: () {
              context.read<BudgetProvider>().deleteGoal(g.id);
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context, String month) {
    final expenseCats = context.read<CategoryProvider>().expenseCategories;

    if (expenseCats.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Créez d'abord une catégorie de dépense."),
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
                    decoration: const InputDecoration(labelText: 'Catégorie'),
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
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(110, 44),
                  ),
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