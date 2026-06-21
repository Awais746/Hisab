import 'package:equatable/equatable.dart';

class BudgetEntity extends Equatable {
  final int? id;
  final int categoryId;
  final double limitAmount;
  final int month;
  final int year;

  const BudgetEntity({
    this.id,
    required this.categoryId,
    required this.limitAmount,
    required this.month,
    required this.year,
  });

  @override
  List<Object?> get props => [id, categoryId, limitAmount, month, year];
}
