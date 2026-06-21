import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final int? id;
  final String name;
  final String icon;
  final String color;
  final String type; // 'Income', 'Expense', 'Both'
  final bool isActive;

  const CategoryEntity({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, name, icon, color, type, isActive];
}
