import 'package:equatable/equatable.dart';

class BudgetModel extends Equatable {
  final int? id;
  final int categoryId;
  final double limitAmount;
  final int month;
  final int year;

  const BudgetModel({
    this.id,
    required this.categoryId,
    required this.limitAmount,
    required this.month,
    required this.year,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'],
      categoryId: json['categoryId'],
      limitAmount: json['limitAmount'],
      month: json['month'],
      year: json['year'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categoryId': categoryId,
      'limitAmount': limitAmount,
      'month': month,
      'year': year,
    };
  }

  BudgetModel copyWith({
    int? id,
    int? categoryId,
    double? limitAmount,
    int? month,
    int? year,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      limitAmount: limitAmount ?? this.limitAmount,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }

  @override
  List<Object?> get props => [id, categoryId, limitAmount, month, year];
}
