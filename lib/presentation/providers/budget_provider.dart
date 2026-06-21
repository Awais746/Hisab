import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/budget.dart';
import '../../domain/usecases/budget_usecases.dart';
import 'providers.dart';

class BudgetState {
  final List<BudgetEntity> budgets;
  final bool isLoading;
  final String? error;

  BudgetState({this.budgets = const [], this.isLoading = false, this.error});

  BudgetState copyWith({
    List<BudgetEntity>? budgets,
    bool? isLoading,
    String? error,
  }) {
    return BudgetState(
      budgets: budgets ?? this.budgets,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class BudgetNotifier extends StateNotifier<BudgetState> {
  final SetBudget _setBudget;
  final GetBudgets _getBudgets;
  final DeleteBudget _deleteBudget;

  BudgetNotifier(this._setBudget, this._getBudgets, this._deleteBudget)
    : super(BudgetState()) {
    loadBudgets();
  }

  Future<void> loadBudgets() async {
    state = state.copyWith(isLoading: true);
    final result = await _getBudgets();
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (budgets) => state = state.copyWith(isLoading: false, budgets: budgets),
    );
  }

  Future<void> setBudget(BudgetEntity budget) async {
    state = state.copyWith(isLoading: true);
    final result = await _setBudget(budget);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (success) => loadBudgets(),
    );
  }

  Future<void> deleteBudget(int id) async {
    state = state.copyWith(isLoading: true);
    final result = await _deleteBudget(id);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (success) => loadBudgets(),
    );
  }
}

final budgetNotifierProvider =
    StateNotifierProvider<BudgetNotifier, BudgetState>((ref) {
      return BudgetNotifier(
        ref.read(setBudgetProvider),
        ref.read(getBudgetsProvider),
        ref.read(deleteBudgetProvider),
      );
    });
