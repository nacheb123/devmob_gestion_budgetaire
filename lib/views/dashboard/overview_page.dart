import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/transaction_provider.dart';
import '../category/category_page.dart';
import '../report/report_page.dart';
import '../settings/budget_goal_page.dart';
import '../settings/profile_page.dart';
import '../transaction/add_transaction_page.dart';
import '../transaction/transaction_list_page.dart';
import 'balance_card.dart';
import 'recent_transactions.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tx = context.watch<TransactionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Bonjour ${auth.user?.displayName ?? ''} 👋'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: 'Transactions',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TransactionListPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.category),
            tooltip: 'Catégories',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CategoryPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.pie_chart),
            tooltip: 'Rapports',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ReportPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.flag),
            tooltip: 'Objectifs',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BudgetGoalPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profil',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          BalanceCard(
            balance: tx.balance,
            income: tx.totalIncome,
            expense: tx.totalExpense,
          ),
          const SizedBox(height: 24),
          const RecentTransactions(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddTransactionPage()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Transaction'),
      ),
    );
  }
}