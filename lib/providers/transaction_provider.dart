import 'dart:async';

import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionService _service = TransactionService();
  StreamSubscription<List<TransactionModel>>? _sub;
  String? _uid;
  List<TransactionModel> _transactions = [];

  List<TransactionModel> get transactions => _transactions;

  double get totalIncome => _transactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => !t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  // Solde = revenus - dépenses
  double get balance => totalIncome - totalExpense;

  void updateUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _transactions = [];

    if (uid == null) {
      Future.microtask(notifyListeners);
      return;
    }

    _sub = _service.watchTransactions(uid).listen((list) {
      _transactions = list;
      notifyListeners();
    });
  }

  Future<void> addTransaction(TransactionModel t) async {
    if (_uid == null) return;
    await _service.addTransaction(_uid!, t);
  }

  Future<void> deleteTransaction(String id) async {
    if (_uid == null) return;
    await _service.deleteTransaction(_uid!, id);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}