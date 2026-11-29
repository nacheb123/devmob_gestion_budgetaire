import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final double amount;
  final DateTime date;
  final String categoryId;
  final String type; // 'income' wala 'expense'
  final String description;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.date,
    required this.categoryId,
    required this.type,
    this.description = '',
  });

  bool get isIncome => type == 'income';

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'categoryId': categoryId,
      'type': type,
      'description': description,
    };
  }

  factory TransactionModel.fromMap(String id, Map<String, dynamic> map) {
    return TransactionModel(
      id: id,
      amount: (map['amount'] ?? 0).toDouble(),
      date: (map['date'] as Timestamp).toDate(),
      categoryId: map['categoryId'] ?? '',
      type: map['type'] ?? 'expense',
      description: map['description'] ?? '',
    );
  }
}