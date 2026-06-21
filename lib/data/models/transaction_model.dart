import 'package:equatable/equatable.dart';

class TransactionModel extends Equatable {
  final int? id;
  final double amount;
  final String type; // 'Income' or 'Expense'
  final int categoryId;
  final int walletId;
  final DateTime date;
  final String note;
  final bool isRecurring;
  final DateTime createdAt;

  const TransactionModel({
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

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      amount: json['amount'],
      type: json['type'],
      categoryId: json['categoryId'],
      walletId: json['walletId'],
      date: DateTime.parse(json['date']),
      note: json['note'],
      isRecurring: json['isRecurring'] == 1,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'type': type,
      'categoryId': categoryId,
      'walletId': walletId,
      'date': date.toIso8601String(),
      'note': note,
      'isRecurring': isRecurring ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  TransactionModel copyWith({
    int? id,
    double? amount,
    String? type,
    int? categoryId,
    int? walletId,
    DateTime? date,
    String? note,
    bool? isRecurring,
    DateTime? createdAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      walletId: walletId ?? this.walletId,
      date: date ?? this.date,
      note: note ?? this.note,
      isRecurring: isRecurring ?? this.isRecurring,
      createdAt: createdAt ?? this.createdAt,
    );
  }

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
