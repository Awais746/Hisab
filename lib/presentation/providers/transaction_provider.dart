import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/usecases/transaction_usecases.dart';
import 'providers.dart';

class TransactionState {
  final List<TransactionEntity> transactions;
  final bool isLoading;
  final String? error;

  TransactionState({
    this.transactions = const [],
    this.isLoading = false,
    this.error,
  });

  TransactionState copyWith({
    List<TransactionEntity>? transactions,
    bool? isLoading,
    String? error,
  }) {
    return TransactionState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class TransactionNotifier extends StateNotifier<TransactionState> {
  final AddTransaction _addTransaction;
  final GetTransactions _getTransactions;
  final UpdateTransaction _updateTransaction;
  final DeleteTransaction _deleteTransaction;

  TransactionNotifier(
    this._addTransaction,
    this._getTransactions,
    this._updateTransaction,
    this._deleteTransaction,
  ) : super(TransactionState()) {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    state = state.copyWith(isLoading: true);
    final result = await _getTransactions();
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (transactions) =>
          state = state.copyWith(isLoading: false, transactions: transactions),
    );
  }

  Future<void> addTransaction(TransactionEntity transaction) async {
    state = state.copyWith(isLoading: true);
    final result = await _addTransaction(transaction);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (success) => loadTransactions(),
    );
  }

  Future<void> updateTransaction(TransactionEntity transaction) async {
    state = state.copyWith(isLoading: true);
    final result = await _updateTransaction(transaction);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (success) => loadTransactions(),
    );
  }

  Future<void> deleteTransaction(int id) async {
    state = state.copyWith(isLoading: true);
    final result = await _deleteTransaction(id);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (success) => loadTransactions(),
    );
  }
}

final transactionNotifierProvider =
    StateNotifierProvider<TransactionNotifier, TransactionState>((ref) {
      return TransactionNotifier(
        ref.read(addTransactionProvider),
        ref.read(getTransactionsProvider),
        ref.read(updateTransactionProvider),
        ref.read(deleteTransactionProvider),
      );
    });
