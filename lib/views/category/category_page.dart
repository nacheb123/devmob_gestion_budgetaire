import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../providers/category_provider.dart';
import 'create_category_page.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoryProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Catégories'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Dépenses'),
              Tab(text: 'Revenus'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _CategoryList(categories: provider.expenseCategories),
            _CategoryList(categories: provider.incomeCategories),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CreateCategoryPage()),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  final List<Category> categories;
  const _CategoryList({required this.categories});

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const Center(child: Text('Aucune catégorie. Ajoutez-en une ➕'));
    }

    return ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, i) {
        final c = categories[i];
        return ListTile(
          leading: CircleAvatar(backgroundColor: Color(c.colorValue)),
          title: Text(c.name),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () =>
                context.read<CategoryProvider>().deleteCategory(c.id),
          ),
        );
      },
    );
  }
}