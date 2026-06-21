import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import '../providers/wallet_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_item.dart';
import '../../core/utils/responsive_utils.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(transactionNotifierProvider.notifier).loadTransactions();
      ref.read(categoryNotifierProvider.notifier).loadCategories();
      ref.read(walletNotifierProvider.notifier).loadWallets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final transactionState = ref.watch(transactionNotifierProvider);
    final categoryState = ref.watch(categoryNotifierProvider);
    final userState = ref.watch(userProvider);
    final username = userState.username;

    // Calculate summary from wallets
    final walletState = ref.watch(walletNotifierProvider);
    double balance = 0;
    for (var w in walletState.wallets) {
      balance += w.balance;
    }

    // Calculate income and expense from transactions
    double income = 0;
    double expense = 0;
    for (var t in transactionState.transactions) {
      if (t.type == 'Income') {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }

    final bool imageExists =
        userState.imagePath != null && File(userState.imagePath!).existsSync();

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: EdgeInsets.only(left: 16.w),
          child: CircleAvatar(
            radius: 18.w,
            backgroundImage: imageExists
                ? FileImage(File(userState.imagePath!))
                : null,
            child: !imageExists ? Icon(Icons.person, size: 20.w) : null,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dashboard', style: TextStyle(fontSize: 14.sp)),
            if (username != null && username.isNotEmpty)
              Text(
                'Welcome $username',
                style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
              ),
          ],
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref
                .read(transactionNotifierProvider.notifier)
                .loadTransactions();
            await ref.read(categoryNotifierProvider.notifier).loadCategories();
            await ref.read(walletNotifierProvider.notifier).loadWallets();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SummaryCard(income: income, expense: expense, balance: balance),
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Text(
                    'Recent Transactions',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (transactionState.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (transactionState.transactions.isEmpty)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.w),
                      child: Text(
                        'No transactions yet',
                        style: TextStyle(fontSize: 16.sp),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: transactionState.transactions.length > 5
                        ? 5
                        : transactionState.transactions.length,
                    itemBuilder: (context, index) {
                      final transaction = transactionState.transactions[index];
                      // Find category safely
                      final category = categoryState.categories.isEmpty
                          ? null
                          : categoryState.categories.firstWhere(
                              (c) => c.id == transaction.categoryId,
                              orElse: () => categoryState.categories.first,
                            );

                      return TransactionItem(
                        transaction: transaction,
                        category: category,
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
