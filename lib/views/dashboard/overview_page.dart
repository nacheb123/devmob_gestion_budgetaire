import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../category/category_page.dart';
import '../transaction/transaction_list_page.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accueil'),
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
            icon: const Icon(Icons.logout),
            tooltip: 'Se déconnecter',
            onPressed: () => auth.logout(),
          ),
        ],
      ),
      body: Center(
        child: Text(
          'Bienvenue ${auth.user?.displayName ?? auth.user?.email ?? ''} 👋',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}