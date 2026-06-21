import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/budget_provider.dart';
import '../providers/category_provider.dart';
import '../providers/transaction_provider.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/category.dart';
import '../../core/utils/responsive_utils.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  void _showSetBudgetDialog(BuildContext context, WidgetRef ref) {
    final categoryState = ref.read(categoryNotifierProvider);
    final amountController = TextEditingController();
    int? selectedCategoryId;

    // Default to current month/year
    final now = DateTime.now();
    int selectedMonth = now.month;
    int selectedYear = now.year;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Set Budget'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: categoryState.categories
                          .where(
                            (c) => c.type == 'Expense',
                          ) // Only expense categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() => selectedCategoryId = val);
                      },
                    ),
                    TextField(
                      controller: amountController,
                      decoration: const InputDecoration(
                        labelText: 'Limit Amount',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    // Simplify: Assume current month/year for now or add pickers
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final amount =
                        double.tryParse(amountController.text) ?? 0.0;
                    if (selectedCategoryId != null && amount > 0) {
                      final budget = BudgetEntity(
                        categoryId: selectedCategoryId!,
                        limitAmount: amount,
                        month: selectedMonth,
                        year: selectedYear,
                      );
                      ref
                          .read(budgetNotifierProvider.notifier)
                          .setBudget(budget);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetState = ref.watch(budgetNotifierProvider);
    final categoryState = ref.watch(categoryNotifierProvider);
    final transactionState = ref.watch(transactionNotifierProvider);

    final now = DateTime.now();
    final currentBudgets = budgetState.budgets
        .where((b) => b.month == now.month && b.year == now.year)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Budgets')),
      body: SafeArea(
        child: budgetState.isLoading
            ? const Center(child: CircularProgressIndicator())
            : currentBudgets.isEmpty
            ? const Center(child: Text('No budgets set for this month'))
            : ListView.builder(
                itemCount: currentBudgets.length,
                itemBuilder: (context, index) {
                  final budget = currentBudgets[index];
                  final category = categoryState.categories.firstWhere(
                    (c) => c.id == budget.categoryId,
                    orElse: () => const CategoryEntity(
                      id: -1,
                      name: 'Unknown',
                      icon: '',
                      color: '',
                      type: '',
                      isActive: false,
                    ),
                  );

                  double spent = 0;
                  for (var t in transactionState.transactions) {
                    if (t.categoryId == budget.categoryId &&
                        t.date.month == budget.month &&
                        t.date.year == budget.year &&
                        t.type == 'Expense') {
                      spent += t.amount;
                    }
                  }

                  final progress = (spent / budget.limitAmount).clamp(0.0, 1.0);
                  final isExceeded = spent > budget.limitAmount;

                  return Card(
                    margin: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                category.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.sp,
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.delete,
                                  size: 20.w,
                                  color: Colors.grey,
                                ),
                                onPressed: () {
                                  ref
                                      .read(budgetNotifierProvider.notifier)
                                      .deleteBudget(budget.id!);
                                },
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey[300],
                            color: isExceeded ? Colors.red : Colors.green,
                            minHeight: 10.h,
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Spent: RS ${spent.toStringAsFixed(0)}',
                                style: TextStyle(
                                  color: isExceeded ? Colors.red : null,
                                  fontSize: 14.sp,
                                ),
                              ),
                              Text(
                                'Limit: RS ${budget.limitAmount.toStringAsFixed(0)}',
                                style: TextStyle(fontSize: 14.sp),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'budget_add_fab',
        onPressed: () => _showSetBudgetDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}
