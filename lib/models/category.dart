class Category {
  final String id;
  final String name;
  final String type; // 'income' (revenu) wala 'expense' (dépense)
  final int colorValue;

  Category({
    required this.id,
    required this.name,
    required this.type,
    required this.colorValue,
  });

  bool get isIncome => type == 'income';

  Map<String, dynamic> toMap() {
    return {'name': name, 'type': type, 'colorValue': colorValue};
  }

  factory Category.fromMap(String id, Map<String, dynamic> map) {
    return Category(
      id: id,
      name: map['name'] ?? '',
      type: map['type'] ?? 'expense',
      colorValue: map['colorValue'] ?? 0xFF009688,
    );
  }
}