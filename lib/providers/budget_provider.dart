import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/budget_goal.dart';
import '../models/transaction_model.dart';
import '../services/budget_service.dart';

class BudgetProvider extends ChangeNotifier {
  final BudgetService _service = BudgetService();
  StreamSubscription<List<BudgetGoal>>? _sub;
  String? _uid;
  List<BudgetGoal> _goals = [];

  List<BudgetGoal> get goals => _goals;

  static String monthKey(DateTime d) => DateFormat('yyyy-MM').format(d);

  void updateUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _goals = [];

    if (uid == null) {
      Future.microtask(notifyListeners);
      return;
    }

    _sub = _service.watchGoals(uid).listen((list) {
      _goals = list;
      notifyListeners();
    });
  }

  List<BudgetGoal> goalsForMonth(String month) =>
      _goals.where((g) => g.month == month).toList();

  // Total dépensé fi catégorie w mois mou3ayan
  static double spentInCategory(
    List<TransactionModel> txs,
    String categoryId,
    String month,
  ) {
    return txs
        .where((t) =>
            !t.isIncome &&
            t.categoryId == categoryId &&
            monthKey(t.date) == month)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // Plafond dépassé ken dépenses >= objectif
  static bool isLimitExceeded(double spent, double limit) => spent >= limit;

  Future<void> setGoal(BudgetGoal goal) async {
    if (_uid == null) return;
    await _service.setGoal(_uid!, goal);
  }

  Future<void> deleteGoal(String id) async {
    if (_uid == null) return;
    await _service.deleteGoal(_uid!, id);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}