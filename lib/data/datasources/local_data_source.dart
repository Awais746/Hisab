import '../../core/constants/app_constants.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/wallet_model.dart';
import '../models/budget_model.dart';
import 'database_helper.dart';

abstract class LocalDataSource {
  // Transactions
  Future<int> addTransaction(TransactionModel transaction);
  Future<List<TransactionModel>> getTransactions();
  Future<int> updateTransaction(TransactionModel transaction);
  Future<int> deleteTransaction(int id);

  // Categories
  Future<int> addCategory(CategoryModel category);
  Future<List<CategoryModel>> getCategories();
  Future<int> updateCategory(CategoryModel category);
  Future<int> deleteCategory(int id);

  // Wallets
  Future<int> addWallet(WalletModel wallet);
  Future<List<WalletModel>> getWallets();
  Future<int> updateWallet(WalletModel wallet);
  Future<int> deleteWallet(int id);

  // Budgets
  Future<int> setBudget(BudgetModel budget);
  Future<List<BudgetModel>> getBudgets();
  Future<int> deleteBudget(int id);
}

class LocalDataSourceImpl implements LocalDataSource {
  final DatabaseHelper databaseHelper;

  LocalDataSourceImpl(this.databaseHelper);

  // Transactions
  @override
  Future<int> addTransaction(TransactionModel transaction) async {
    final db = await databaseHelper.database;
    return await db.insert(AppConstants.tableTransaction, transaction.toJson());
  }

  @override
  Future<List<TransactionModel>> getTransactions() async {
    final db = await databaseHelper.database;
    final result = await db.query(
      AppConstants.tableTransaction,
      orderBy: 'date DESC',
    );
    return result.map((json) => TransactionModel.fromJson(json)).toList();
  }

  @override
  Future<int> updateTransaction(TransactionModel transaction) async {
    final db = await databaseHelper.database;
    return await db.update(
      AppConstants.tableTransaction,
      transaction.toJson(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  @override
  Future<int> deleteTransaction(int id) async {
    final db = await databaseHelper.database;
    return await db.delete(
      AppConstants.tableTransaction,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Categories
  @override
  Future<int> addCategory(CategoryModel category) async {
    final db = await databaseHelper.database;
    return await db.insert(AppConstants.tableCategory, category.toJson());
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final db = await databaseHelper.database;
    final result = await db.query(AppConstants.tableCategory);
    return result.map((json) => CategoryModel.fromJson(json)).toList();
  }

  @override
  Future<int> updateCategory(CategoryModel category) async {
    final db = await databaseHelper.database;
    return await db.update(
      AppConstants.tableCategory,
      category.toJson(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  @override
  Future<int> deleteCategory(int id) async {
    final db = await databaseHelper.database;
    return await db.delete(
      AppConstants.tableCategory,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Wallets
  @override
  Future<int> addWallet(WalletModel wallet) async {
    final db = await databaseHelper.database;
    return await db.insert(AppConstants.tableWallet, wallet.toJson());
  }

  @override
  Future<List<WalletModel>> getWallets() async {
    final db = await databaseHelper.database;
    final result = await db.query(AppConstants.tableWallet);
    return result.map((json) => WalletModel.fromJson(json)).toList();
  }

  @override
  Future<int> updateWallet(WalletModel wallet) async {
    final db = await databaseHelper.database;
    return await db.update(
      AppConstants.tableWallet,
      wallet.toJson(),
      where: 'id = ?',
      whereArgs: [wallet.id],
    );
  }

  @override
  Future<int> deleteWallet(int id) async {
    final db = await databaseHelper.database;
    return await db.delete(
      AppConstants.tableWallet,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Budgets
  @override
  Future<int> setBudget(BudgetModel budget) async {
    final db = await databaseHelper.database;
    // Check if budget exists for this category/month/year
    final result = await db.query(
      AppConstants.tableBudget,
      where: 'categoryId = ? AND month = ? AND year = ?',
      whereArgs: [budget.categoryId, budget.month, budget.year],
    );

    if (result.isNotEmpty) {
      return await db.update(
        AppConstants.tableBudget,
        budget.toJson(),
        where: 'id = ?',
        whereArgs: [result.first['id']],
      );
    } else {
      return await db.insert(AppConstants.tableBudget, budget.toJson());
    }
  }

  @override
  Future<List<BudgetModel>> getBudgets() async {
    final db = await databaseHelper.database;
    final result = await db.query(AppConstants.tableBudget);
    return result.map((json) => BudgetModel.fromJson(json)).toList();
  }

  @override
  Future<int> deleteBudget(int id) async {
    final db = await databaseHelper.database;
    return await db.delete(
      AppConstants.tableBudget,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
