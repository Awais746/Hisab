import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_item.dart';
import '../providers/category_provider.dart';
import '../../core/utils/responsive_utils.dart';

class TransactionListScreen extends ConsumerWidget {
  const TransactionListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionState = ref.watch(transactionNotifierProvider);
    final categoryState = ref.watch(categoryNotifierProvider);

    // Group transactions by date
    final groupedTransactions = <String, List<dynamic>>{};
    for (var transaction in transactionState.transactions) {
      final date = DateFormat('yyyy-MM-dd').format(transaction.date);
      if (!groupedTransactions.containsKey(date)) {
        groupedTransactions[date] = [];
      }
      groupedTransactions[date]!.add(transaction);
    }

    final sortedKeys = groupedTransactions.keys.toList()
      ..sort((a, b) => b.compareTo(a)); // Newest first

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: SafeArea(
        child: transactionState.isLoading
            ? const Center(child: CircularProgressIndicator())
            : sortedKeys.isEmpty
            ? const Center(child: Text('No transactions found'))
            : ListView.builder(
                itemCount: sortedKeys.length,
                itemBuilder: (context, index) {
                  final dateKey = sortedKeys[index];
                  final transactionsForDate = groupedTransactions[dateKey]!;
                  final date = DateTime.parse(dateKey);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 8.h,
                        ),
                        child: Text(
                          DateFormat('EEEE, MMM d, y').format(date),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                      ...transactionsForDate.map((transaction) {
                        final category = categoryState.categories.firstWhere(
                          (c) => c.id == transaction.categoryId,
                          orElse: () => categoryState.categories.first,
                        );
                        return Dismissible(
                          key: ValueKey(transaction.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Icon(
                              Icons.delete,
                              color: Colors.white,
                              size: 24.w,
                            ),
                          ),
                          onDismissed: (direction) {
                            ref
                                .read(transactionNotifierProvider.notifier)
                                .deleteTransaction(transaction.id!);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Transaction deleted'),
                              ),
                            );
                          },
                          child: TransactionItem(
                            transaction: transaction,
                            category: category,
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
