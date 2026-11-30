import 'dart:async';

import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/category_service.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryService _service = CategoryService();
  StreamSubscription<List<Category>>? _sub;
  String? _uid;
  List<Category> _categories = [];

  List<Category> get categories => _categories;
  List<Category> get incomeCategories =>
      _categories.where((c) => c.isIncome).toList();
  List<Category> get expenseCategories =>
      _categories.where((c) => !c.isIncome).toList();

  // Yetnada kif l'utilisateur ybaddel (login / logout)
  void updateUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _categories = [];

    if (uid == null) {
      Future.microtask(notifyListeners);
      return;
    }

    _sub = _service.watchCategories(uid).listen((list) {
      _categories = list;
      notifyListeners();
    });
  }

  Category? findById(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> addCategory(Category category) async {
    if (_uid == null) return;
    await _service.addCategory(_uid!, category);
  }

  Future<void> deleteCategory(String id) async {
    if (_uid == null) return;
    await _service.deleteCategory(_uid!, id);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}