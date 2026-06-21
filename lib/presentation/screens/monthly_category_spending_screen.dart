import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import '../../core/utils/responsive_utils.dart';
import '../../domain/entities/category.dart';

class MonthlyCategorySpendingScreen extends ConsumerStatefulWidget {
  const MonthlyCategorySpendingScreen({super.key});

  @override
  ConsumerState<MonthlyCategorySpendingScreen> createState() =>
      _MonthlyCategorySpendingScreenState();
}

class _MonthlyCategorySpendingScreenState
    extends ConsumerState<MonthlyCategorySpendingScreen> {
  DateTime _selectedMonth = DateTime.now();

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final transactionState = ref.watch(transactionNotifierProvider);
    final categoryState = ref.watch(categoryNotifierProvider);

    // Filter transactions for selected month and year, type 'Expense'
    final monthlyExpenses = transactionState.transactions.where((t) {
      return t.date.month == _selectedMonth.month &&
          t.date.year == _selectedMonth.year &&
          t.type == 'Expense';
    }).toList();

    // Group by categoryId and sum amounts
    final spendingPerCategory = <int, double>{};
    double totalMonthlyExpense = 0;

    for (var transaction in monthlyExpenses) {
      spendingPerCategory[transaction.categoryId] =
          (spendingPerCategory[transaction.categoryId] ?? 0) +
          transaction.amount;
      totalMonthlyExpense += transaction.amount;
    }

    // Sort categories by spending amount (descending)
    final sortedCategoryIds = spendingPerCategory.keys.toList()
      ..sort(
        (a, b) => spendingPerCategory[b]!.compareTo(spendingPerCategory[a]!),
      );

    return Scaffold(
      appBar: AppBar(title: const Text('Category Spending')),
      body: SafeArea(
        child: Column(
          children: [
            // Month Picker Header
            Container(
              padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    onPressed: _previousMonth,
                  ),
                  Text(
                    DateFormat('MMMM yyyy').format(_selectedMonth),
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios),
                    onPressed: _nextMonth,
                  ),
                ],
              ),
            ),

            // Summary Info
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Monthly Expense',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'RS ${totalMonthlyExpense.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Category List
            Expanded(
              child: sortedCategoryIds.isEmpty
                  ? Center(
                      child: Text(
                        'No expenses found for this month',
                        style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: sortedCategoryIds.length,
                      itemBuilder: (context, index) {
                        final categoryId = sortedCategoryIds[index];
                        final amount = spendingPerCategory[categoryId]!;
                        final percentage = totalMonthlyExpense > 0
                            ? (amount / totalMonthlyExpense)
                            : 0.0;

                        final category = categoryState.categories.firstWhere(
                          (c) => c.id == categoryId,
                          orElse: () => const CategoryEntity(
                            id: -1,
                            name: 'Other',
                            icon: 'category',
                            color: '0xFF9E9E9E',
                            type: 'Expense',
                            isActive: true,
                          ),
                        );

                        return Card(
                          margin: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 8.h,
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(12.w),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: Color(
                                        int.tryParse(category.color) ??
                                            0xFF9E9E9E,
                                      ),
                                      child: Icon(
                                        _getIconData(category.icon),
                                        color: Colors.white,
                                        size: 20.w,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            category.name,
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          LinearProgressIndicator(
                                            value: percentage,
                                            backgroundColor: Colors.grey[200],
                                            color: Color(
                                              int.tryParse(category.color) ??
                                                  0xFF9E9E9E,
                                            ),
                                            minHeight: 6.h,
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Text(
                                      'RS ${amount.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 4.h),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    '${(percentage * 100).toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'fastfood':
        return Icons.fastfood;
      case 'commute':
        return Icons.commute;
      case 'home':
        return Icons.home;
      case 'lightbulb':
        return Icons.lightbulb;
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'movie':
        return Icons.movie;
      case 'attach_money':
        return Icons.attach_money;
      case 'computer':
        return Icons.computer;
      default:
        return Icons.category;
    }
  }
}
