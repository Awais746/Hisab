import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/transaction.dart';
import '../providers/category_provider.dart';
import 'transaction_item.dart';

class TransactionList extends ConsumerWidget {
  final List<TransactionEntity> transactions;

  const TransactionList({super.key, required this.transactions});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoryState = ref.watch(categoryNotifierProvider);

    if (transactions.isEmpty) {
      return const Center(child: Text('No transactions yet.'));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final transaction = transactions[index];
        final category = categoryState.categories.firstWhere(
          (c) => c.id == transaction.categoryId,
          orElse: () =>
              categoryState.categories.first, // Fallback need better handling
        );
        return TransactionItem(transaction: transaction, category: category);
      },
    );
  }
}
