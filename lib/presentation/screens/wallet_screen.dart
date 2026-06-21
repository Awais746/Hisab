import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/wallet_provider.dart';
import '../../domain/entities/wallet.dart';
import '../../core/utils/responsive_utils.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  void _showAddEditwalletDialog(
    BuildContext context,
    WidgetRef ref, {
    WalletEntity? wallet,
  }) {
    final nameController = TextEditingController(text: wallet?.name ?? '');
    final balanceController = TextEditingController(
      text: wallet?.balance.toString() ?? '0.0',
    );
    String selectedType = wallet?.type ?? 'Cash';
    final types = ['Cash', 'Bank', 'Card', 'Mobile Wallet'];

    showDialog(
      context: context,
      builder: (context) {
        // Calculate width primarily for mobile but safe for tablet
        final double dialogWidth = MediaQuery.of(context).size.width * 0.9;

        return AlertDialog(
          title: Text(
            wallet == null ? 'Add Wallet' : 'Edit Wallet',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          content: Container(
            width: dialogWidth,
            constraints: const BoxConstraints(
              maxWidth: 500,
            ), // Max width for tablets/desktop
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  TextField(
                    controller: nameController,
                    style: const TextStyle(fontSize: 18),
                    decoration: const InputDecoration(
                      labelText: 'Wallet Name',
                      labelStyle: TextStyle(fontSize: 16),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 12,
                      ),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: balanceController,
                    style: const TextStyle(fontSize: 18),
                    decoration: const InputDecoration(
                      labelText: 'Initial Balance',
                      labelStyle: TextStyle(fontSize: 16),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 12,
                      ),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    initialValue: selectedType,
                    style: TextStyle(
                      fontSize: 18,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    // Note: DropdownMenuItem style needs to be handled if strictly black isn't desired in dark mode,
                    // but typically it inherits. We'll set generic style or let theme handle color, just size.
                    // Actually, for Dark Mode compatibility (from previous task), we should avoid hardcoded Black if possible,
                    // or ensure it matches the Theme. 'Theme.of(context).textTheme.bodyLarge' is safer.
                    // However, standard DropdownButton uses the theme. Let's just set fontSize.
                    items: types
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(
                              t,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => selectedType = val!,
                    decoration: const InputDecoration(
                      labelText: 'Type',
                      labelStyle: TextStyle(fontSize: 16),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 12,
                      ),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(fontSize: 16)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              onPressed: () {
                final name = nameController.text;
                final balance = double.tryParse(balanceController.text) ?? 0.0;

                if (name.isNotEmpty) {
                  if (wallet == null) {
                    final newWallet = WalletEntity(
                      name: name,
                      balance: balance,
                      type: selectedType,
                    );
                    ref
                        .read(walletNotifierProvider.notifier)
                        .addWallet(newWallet);
                  } else {
                    final updatedWallet = WalletEntity(
                      id: wallet.id,
                      name: name,
                      balance: balance,
                      type: selectedType,
                    );
                    ref
                        .read(walletNotifierProvider.notifier)
                        .updateWallet(updatedWallet);
                  }
                  Navigator.pop(context);
                }
              },
              child: Text(
                wallet == null ? 'Add' : 'Save',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletState = ref.watch(walletNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Wallets')),
      body: SafeArea(
        child: walletState.isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: walletState.wallets.length,
                itemBuilder: (context, index) {
                  final wallet = walletState.wallets[index];
                  return Card(
                    margin: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 20.w,
                        child: Icon(_getIconForType(wallet.type), size: 20.w),
                      ),
                      title: Text(
                        wallet.name,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        wallet.type,
                        style: TextStyle(fontSize: 14.sp),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'RS ${wallet.balance.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.edit,
                              color: Colors.blue,
                              size: 20.w,
                            ),
                            onPressed: () => _showAddEditwalletDialog(
                              context,
                              ref,
                              wallet: wallet,
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.delete,
                              color: Colors.red,
                              size: 20.w,
                            ),
                            onPressed: () {
                              // Confirm delete
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Delete Wallet?'),
                                  content: const Text(
                                    'This will delete all transactions associated with this wallet.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        ref
                                            .read(
                                              walletNotifierProvider.notifier,
                                            )
                                            .deleteWallet(wallet.id!);
                                        Navigator.pop(ctx);
                                      },
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'wallet_add_fab',
        onPressed: () => _showAddEditwalletDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'Cash':
        return Icons.money;
      case 'Bank':
        return Icons.account_balance;
      case 'Card':
        return Icons.credit_card;
      case 'Mobile Wallet':
        return Icons.smartphone;
      default:
        return Icons.account_balance_wallet;
    }
  }
}
