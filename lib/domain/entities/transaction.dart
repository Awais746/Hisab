import 'package:equatable/equatable.dart';

class TransactionEntity extends Equatable {
  final int? id;
  final double amount;
  final String type; // 'Income' or 'Expense'
  final int categoryId;
  final int walletId;
  final DateTime date;
  final String note;
  final bool isRecurring;
  final DateTime createdAt;

  const TransactionEntity({
    this.id,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.walletId,
    required this.date,
    required this.note,
    required this.isRecurring,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    amount,
    type,
    categoryId,
    walletId,
    date,
    note,
    isRecurring,
    createdAt,
  ];
}
