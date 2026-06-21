import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/wallet.dart';
import '../providers/wallet_provider.dart';
import '../providers/transaction_provider.dart';
import '../screens/add_transaction_screen.dart';
import '../../core/utils/responsive_utils.dart';

class TransactionItem extends ConsumerWidget {
  final TransactionEntity transaction;
  final CategoryEntity? category;

  const TransactionItem({super.key, required this.transaction, this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isExpense = transaction.type == 'Expense';
    final color = isExpense ? Colors.red : Colors.green;
    final formattedDate = DateFormat('MMM d, y').format(transaction.date);

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        leading: CircleAvatar(
          radius: 20.w,
          backgroundColor: category?.color != null
              ? Color(int.parse(category!.color))
              : Colors.grey,
          child: Icon(
            category?.icon != null
                ? _getIconData(category!.icon)
                : Icons.category,
            color: Colors.white,
            size: 20.w,
          ),
        ),
        title: Text(
          category?.name ?? 'Unknown',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(formattedDate, style: TextStyle(fontSize: 14.sp)),
            if (transaction.note.isNotEmpty)
              Text(
                transaction.note,
                style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${isExpense ? '-' : '+'}RS ${transaction.amount.toStringAsFixed(0)}',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'Edit') {
                  // Navigate to Edit Screen
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          AddTransactionScreen(transactionToEdit: transaction),
                    ),
                  );
                } else if (value == 'Delete') {
                  // Delete Transaction Logic
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete Transaction?'),
                      content: const Text(
                        'This will revert the balance change on the wallet.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text(
                            'Delete',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true) {
                    // Revert Wallet Balance
                    final walletState = ref.read(walletNotifierProvider);
                    final wallet = walletState.wallets.firstWhere(
                      (w) => w.id == transaction.walletId,
                      orElse: () => WalletEntity(
                        id: -1,
                        name: 'Error',
                        balance: 0,
                        type: 'Cash',
                      ),
                    );

                    if (wallet.id != -1) {
                      final newBalance = transaction.type == 'Income'
                          ? wallet.balance - transaction.amount
                          : wallet.balance + transaction.amount;

                      final updatedWallet = WalletEntity(
                        id: wallet.id,
                        name: wallet.name,
                        balance: newBalance,
                        type: wallet.type,
                      );

                      await ref
                          .read(walletNotifierProvider.notifier)
                          .updateWallet(updatedWallet);
                      await ref
                          .read(transactionNotifierProvider.notifier)
                          .deleteTransaction(transaction.id!);
                    }
                  }
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'Edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'Delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    // Mapping string to IconData
    // In a real app, this should be more comprehensive or use a package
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
      case 'category':
        return Icons.category;
      default:
        return Icons.category;
    }
  }
}
