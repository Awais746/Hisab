import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/wallet.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import '../providers/wallet_provider.dart';
import '../../core/utils/responsive_utils.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  final TransactionEntity? transactionToEdit;

  const AddTransactionScreen({super.key, this.transactionToEdit});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String _type = 'Expense'; // Income or Expense
  DateTime _selectedDate = DateTime.now();
  int? _selectedCategoryId;
  int? _selectedWalletId;
  bool _isRecurring = false;

  @override
  void initState() {
    super.initState();
    // Ensure wallets are loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(walletNotifierProvider.notifier).loadWallets();
      ref.read(categoryNotifierProvider.notifier).loadCategories();
    });

    if (widget.transactionToEdit != null) {
      final t = widget.transactionToEdit!;
      _amountController.text = t.amount.toString();
      _noteController.text = t.note;
      _type = t.type;
      _selectedDate = t.date;
      _selectedCategoryId = t.categoryId;
      _selectedWalletId = t.walletId;
      _isRecurring = t.isRecurring;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submitData() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCategoryId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a category')),
        );
        return;
      }
      if (_selectedWalletId == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Please select a wallet')));
        return;
      }

      final walletState = ref.read(walletNotifierProvider);
      final selectedWallet = walletState.wallets.firstWhere(
        (w) => w.id == _selectedWalletId,
        orElse: () => WalletEntity(id: -1, name: '', balance: 0, type: ''),
      );

      if (selectedWallet.id == -1) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Invalid Wallet')));
        return;
      }

      final amount = double.parse(_amountController.text);

      // Validation: Check sufficiency of funds for Expense
      if (_type == 'Expense') {
        double availableBalance = selectedWallet.balance;

        // If editing, adjust available balance based on the previous transaction's effect
        if (widget.transactionToEdit != null) {
          final oldT = widget.transactionToEdit!;
          if (oldT.walletId == selectedWallet.id) {
            if (oldT.type == 'Expense') {
              availableBalance += oldT.amount; // Credit back the old expense
            } else {
              availableBalance -= oldT
                  .amount; // Debit the old income (rare case: switching income to expense)
            }
          }
        }

        if (amount > availableBalance) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Insufficient wallet balance! Available: RS ${availableBalance.toStringAsFixed(0)}',
              ),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      // Prepare Transaction Object
      // Prepare Transaction Object
      final transaction = TransactionEntity(
        id: widget.transactionToEdit?.id,
        amount: double.parse(_amountController.text),
        type: _type,
        categoryId: _selectedCategoryId!,
        walletId: _selectedWalletId!,
        date: _selectedDate,
        note: _noteController.text,
        isRecurring: _isRecurring,
        createdAt: widget.transactionToEdit?.createdAt ?? DateTime.now(),
      );

      if (widget.transactionToEdit != null) {
        // --- EDIT SCENARIO ---
        final oldT = widget.transactionToEdit!;

        // 1. Revert Old Wallet Balance
        final oldWallet = walletState.wallets.firstWhere(
          (w) => w.id == oldT.walletId,
          orElse: () => WalletEntity(id: -1, name: '', balance: 0, type: ''),
        );

        if (oldWallet.id != -1) {
          final correctedBalance = oldT.type == 'Income'
              ? oldWallet.balance - oldT.amount
              : oldWallet.balance + oldT.amount;

          await ref
              .read(walletNotifierProvider.notifier)
              .updateWallet(oldWallet.copyWith(balance: correctedBalance));
        }

        // 2. Apply New Transaction Effect
        // Fetch fresh wallet state to ensure we build upon the reverted balance if it's the same wallet
        // However, since we just awaited the update, the provider should be updated?
        // Actually, reading the provider immediately might give the old state depending on implementation.
        // Safest way is to read from the container again or find the specific wallet in the list.

        // For now, let's assume we need to calculate the balance carefully.
        // If wallet IDs are different, it's easy. If same, we must ensure we use the 'correctedBalance'.

        WalletEntity? targetWallet;
        double baseBalance = 0;

        if (oldT.walletId == _selectedWalletId && oldWallet.id != -1) {
          // Same wallet: use the corrected balance we just calculated
          baseBalance = oldT.type == 'Income'
              ? oldWallet.balance - oldT.amount
              : oldWallet.balance + oldT.amount;
          targetWallet = oldWallet; // ID and Name are same
        } else {
          // Different wallet: Find it in the original list (or ideally refetch)
          // Since we haven't modified the NEW wallet yet, the list from 'walletState' (captured before await) is valid for the NEW wallet.
          targetWallet = walletState.wallets.firstWhere(
            (w) => w.id == _selectedWalletId,
            orElse: () => WalletEntity(id: -1, name: '', balance: 0, type: ''),
          );
          baseBalance = targetWallet.balance;
        }

        if (targetWallet.id != -1) {
          final newAmount = transaction.amount;
          final newBalance = _type == 'Income'
              ? baseBalance + newAmount
              : baseBalance - newAmount;
          await ref
              .read(walletNotifierProvider.notifier)
              .updateWallet(targetWallet.copyWith(balance: newBalance));
        }

        await ref
            .read(transactionNotifierProvider.notifier)
            .updateTransaction(transaction);
      } else {
        // --- ADD SCENARIO ---
        final wallet = walletState.wallets.firstWhere(
          (w) => w.id == _selectedWalletId,
          orElse: () =>
              WalletEntity(id: -1, name: 'Error', balance: 0, type: 'Cash'),
        );

        if (wallet.id != -1) {
          final amount = transaction.amount;
          final newBalance = _type == 'Income'
              ? wallet.balance + amount
              : wallet.balance - amount;

          final updatedWallet = wallet.copyWith(balance: newBalance);
          await ref
              .read(walletNotifierProvider.notifier)
              .updateWallet(updatedWallet);
        }

        await ref
            .read(transactionNotifierProvider.notifier)
            .addTransaction(transaction);
      }

      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryState = ref.watch(categoryNotifierProvider);
    final walletState = ref.watch(walletNotifierProvider);

    // Filter categories by type
    final categories = categoryState.categories
        .where((c) => c.type == _type || c.type == 'Both')
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Add Transaction')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Amount
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    prefixText: 'RS ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.w),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter amount';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Invalid number';
                    }
                    if (double.parse(value) <= 0) {
                      return 'Must be positive';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20.h),

                // 2. Type (Income/Expense)
                Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'Expense',
                            label: Text('Expense'),
                          ),
                          ButtonSegment(value: 'Income', label: Text('Income')),
                        ],
                        selected: {_type},
                        onSelectionChanged: (Set<String> newSelection) {
                          setState(() {
                            _type = newSelection.first;
                            _selectedCategoryId = null; // Reset category
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 3. Category
                DropdownButtonFormField<int>(
                  initialValue: _selectedCategoryId,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.w),
                    ),
                    prefixIcon: Icon(Icons.category, size: 24.w),
                  ),
                  items: categories.map((CategoryEntity category) {
                    return DropdownMenuItem<int>(
                      value: category.id,
                      child: Text(category.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategoryId = value;
                    });
                  },
                  validator: (value) => value == null ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                // 4. Wallet
                DropdownButtonFormField<int>(
                  initialValue: _selectedWalletId,
                  decoration: InputDecoration(
                    labelText: 'Wallet',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.w),
                    ),
                    prefixIcon: Icon(Icons.account_balance_wallet, size: 24.w),
                  ),
                  items: walletState.wallets.map((WalletEntity wallet) {
                    return DropdownMenuItem<int>(
                      value: wallet.id,
                      child: Text(
                        '${wallet.name} (RS ${wallet.balance.toStringAsFixed(0)})',
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedWalletId = value;
                    });
                  },
                  validator: (value) => value == null ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                // 5. Date
                InkWell(
                  onTap: () => _selectDate(context),
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Date',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      DateFormat('EEE, MMM d, y').format(_selectedDate),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 6. Note
                TextFormField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    labelText: 'Note (Optional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.description),
                  ),
                ),
                SizedBox(height: 32.h),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: FilledButton(
                    onPressed: _submitData,
                    child: Text(
                      'Save Transaction',
                      style: TextStyle(fontSize: 16.sp),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
