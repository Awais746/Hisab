import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/database_helper.dart';
import '../../data/datasources/local_data_source.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../data/repositories/wallet_repository_impl.dart';
import '../../data/repositories/budget_repository_impl.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/usecases/transaction_usecases.dart';
import '../../domain/usecases/category_usecases.dart';
import '../../domain/usecases/wallet_usecases.dart';
import '../../domain/usecases/budget_usecases.dart';

// Data Source
final databaseHelperProvider = Provider<DatabaseHelper>(
  (ref) => DatabaseHelper.instance,
);

final localDataSourceProvider = Provider<LocalDataSource>((ref) {
  return LocalDataSourceImpl(ref.read(databaseHelperProvider));
});

// Repositories
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepositoryImpl(ref.read(localDataSourceProvider));
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepositoryImpl(ref.read(localDataSourceProvider));
});

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return WalletRepositoryImpl(ref.read(localDataSourceProvider));
});

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepositoryImpl(ref.read(localDataSourceProvider));
});

// Use Cases - Transactions
final addTransactionProvider = Provider(
  (ref) => AddTransaction(ref.read(transactionRepositoryProvider)),
);
final getTransactionsProvider = Provider(
  (ref) => GetTransactions(ref.read(transactionRepositoryProvider)),
);
final updateTransactionProvider = Provider(
  (ref) => UpdateTransaction(ref.read(transactionRepositoryProvider)),
);
final deleteTransactionProvider = Provider(
  (ref) => DeleteTransaction(ref.read(transactionRepositoryProvider)),
);

// Use Cases - Categories
final addCategoryProvider = Provider(
  (ref) => AddCategory(ref.read(categoryRepositoryProvider)),
);
final getCategoriesProvider = Provider(
  (ref) => GetCategories(ref.read(categoryRepositoryProvider)),
);
final updateCategoryProvider = Provider(
  (ref) => UpdateCategory(ref.read(categoryRepositoryProvider)),
);
final deleteCategoryProvider = Provider(
  (ref) => DeleteCategory(ref.read(categoryRepositoryProvider)),
);

// Use Cases - Wallets
final addWalletProvider = Provider(
  (ref) => AddWallet(ref.read(walletRepositoryProvider)),
);
final getWalletsProvider = Provider(
  (ref) => GetWallets(ref.read(walletRepositoryProvider)),
);
final updateWalletProvider = Provider(
  (ref) => UpdateWallet(ref.read(walletRepositoryProvider)),
);
final deleteWalletProvider = Provider(
  (ref) => DeleteWallet(ref.read(walletRepositoryProvider)),
);

// Use Cases - Budgets
final setBudgetProvider = Provider(
  (ref) => SetBudget(ref.read(budgetRepositoryProvider)),
);
final getBudgetsProvider = Provider(
  (ref) => GetBudgets(ref.read(budgetRepositoryProvider)),
);
final deleteBudgetProvider = Provider(
  (ref) => DeleteBudget(ref.read(budgetRepositoryProvider)),
);
