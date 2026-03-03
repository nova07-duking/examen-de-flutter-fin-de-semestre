import '../../domain/entities/budget_entity.dart';

class BudgetModel extends BudgetEntity {
  BudgetModel({
    required super.id,
    required super.categoryId,
    required super.limitAmount,
    required super.month,
    super.userId,
  });

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'],
      categoryId: map['category_id'],
      limitAmount: map['limit_amount'],
      month: DateTime.parse(map['month']),
      userId: map['user_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'limit_amount': limitAmount,
      'month': '${month.year}-${month.month.toString().padLeft(2, '0')}-01',
      'user_id': userId,
    };
  }
}
