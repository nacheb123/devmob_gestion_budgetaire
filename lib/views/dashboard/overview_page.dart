import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import '../settings/budget_goal_page.dart';
import '../transaction/add_transaction_page.dart';
import '../transaction/transaction_list_page.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  static const _green = Color(0xFF0B7A5E);
  static const _red = Color(0xFFC0392B);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tx = context.watch<TransactionProvider>();
    final cats = context.watch<CategoryProvider>();
    final budget = context.watch<BudgetProvider>();

    final name = auth.user?.displayName ?? '';
    final month = BudgetProvider.monthKey(DateTime.now());
    final goals = budget.goalsForMonth(month);

    // Objectif le plus avancé (ratio dépensé / plafond)
    ({String name, double spent, double limit})? topGoal;
    double bestRatio = -1;
    for (final g in goals) {
      final spent =
          BudgetProvider.spentInCategory(tx.transactions, g.categoryId, month);
      final ratio = g.limit > 0 ? spent / g.limit : 0.0;
      if (ratio > bestRatio) {
        bestRatio = ratio;
        topGoal = (
          name: cats.findById(g.categoryId)?.name ?? 'Catégorie',
          spent: spent,
          limit: g.limit,
        );
      }
    }

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          children: [
            _header(name),
            Transform.translate(
              offset: const Offset(0, -70),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _balanceCard(tx),
                        if (topGoal != null) ...[
                          const SizedBox(height: 14),
                          _goalCard(context, topGoal),
                        ],
                        const SizedBox(height: 20),
                        _recentHeader(context),
                        const SizedBox(height: 8),
                        if (tx.transactions.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: Text('Aucune transaction')),
                          )
                        else
                          for (final t in tx.transactions.take(5))
                            _tile(t, cats),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddTransactionPage()),
        ),
        backgroundColor: _green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Transaction'),
      ),
    );
  }

  Widget _header(String name) {
    return SizedBox(
      height: 190,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/login_header.jpg', fit: BoxFit.cover),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _green.withValues(alpha: 0.6),
                  _green.withValues(alpha: 0.93),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bonjour, $name 👋',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Voici votre budget du mois.',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _balanceCard(TransactionProvider tx) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _green,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Solde global',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
          ),
          const SizedBox(height: 6),
          Text(
            '${tx.balance.toStringAsFixed(2)} DT',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: _mini('Revenus', tx.totalIncome)),
              Expanded(child: _mini('Dépenses', tx.totalExpense)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mini(String label, double amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: 13,
          ),
        ),
        Text(
          '${amount.toStringAsFixed(2)} DT',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _goalCard(
    BuildContext context,
    ({String name, double spent, double limit}) g,
  ) {
    final exceeded = BudgetProvider.isLimitExceeded(g.spent, g.limit);
    final progress = g.limit > 0 ? (g.spent / g.limit).clamp(0.0, 1.0) : 0.0;
    final color = exceeded ? _red : _green;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const BudgetGoalPage()),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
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
                    'Objectif ${g.name}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  '${g.spent.toStringAsFixed(0)} / ${g.limit.toStringAsFixed(0)} DT',
                  style: TextStyle(
                    color: exceeded ? _red : Colors.grey.shade700,
                    fontWeight: exceeded ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: color,
                backgroundColor: const Color(0xFFE6E6E1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recentHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Transactions récentes',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const Scaffold(
              body: SafeArea(child: TransactionListPage()),
            )),
          ),
          child: const Text('Tout voir'),
        ),
      ],
    );
  }

  Widget _tile(dynamic t, CategoryProvider cats) {
    final cat = cats.findById(t.categoryId);
    final color = t.isIncome ? _green : _red;
    final sign = t.isIncome ? '+' : '-';
    final catColor = cat != null ? Color(cat.colorValue) : Colors.grey;

    return Container(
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
                    fontSize: 15,
                  ),
                ),
                Text(
                  DateFormat('dd/MM/yyyy').format(t.date),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),
          Text(
            '$sign${t.amount.toStringAsFixed(2)} DT',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}