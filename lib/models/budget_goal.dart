class BudgetGoal {
  final String id;
  final String categoryId;
  final String month; // exemple: "2026-11"
  final double limit; // el plafond, exemple: 150

  BudgetGoal({
    required this.id,
    required this.categoryId,
    required this.month,
    required this.limit,
  });

  Map<String, dynamic> toMap() {
    return {'categoryId': categoryId, 'month': month, 'limit': limit};
  }

  factory BudgetGoal.fromMap(String id, Map<String, dynamic> map) {
    return BudgetGoal(
      id: id,
      categoryId: map['categoryId'] ?? '',
      month: map['month'] ?? '',
      limit: (map['limit'] ?? 0).toDouble(),
    );
  }
}