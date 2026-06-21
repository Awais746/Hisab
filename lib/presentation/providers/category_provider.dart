import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/category.dart';
import '../../domain/usecases/category_usecases.dart';
import 'providers.dart';

class CategoryState {
  final List<CategoryEntity> categories;
  final bool isLoading;
  final String? error;

  CategoryState({
    this.categories = const [],
    this.isLoading = false,
    this.error,
  });

  CategoryState copyWith({
    List<CategoryEntity>? categories,
    bool? isLoading,
    String? error,
  }) {
    return CategoryState(
      categories: categories ?? this.categories,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class CategoryNotifier extends StateNotifier<CategoryState> {
  final AddCategory _addCategory;
  final GetCategories _getCategories;
  final UpdateCategory _updateCategory;
  final DeleteCategory _deleteCategory;

  CategoryNotifier(
    this._addCategory,
    this._getCategories,
    this._updateCategory,
    this._deleteCategory,
  ) : super(CategoryState()) {
    loadCategories();
  }

  Future<void> loadCategories() async {
    state = state.copyWith(isLoading: true);
    final result = await _getCategories();
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (categories) =>
          state = state.copyWith(isLoading: false, categories: categories),
    );
  }

  Future<void> addCategory(CategoryEntity category) async {
    state = state.copyWith(isLoading: true);
    final result = await _addCategory(category);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (success) => loadCategories(),
    );
  }

  Future<void> updateCategory(CategoryEntity category) async {
    state = state.copyWith(isLoading: true);
    final result = await _updateCategory(category);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (success) => loadCategories(),
    );
  }

  Future<void> deleteCategory(int id) async {
    state = state.copyWith(isLoading: true);
    final result = await _deleteCategory(id);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (success) => loadCategories(),
    );
  }
}

final categoryNotifierProvider =
    StateNotifierProvider<CategoryNotifier, CategoryState>((ref) {
      return CategoryNotifier(
        ref.read(addCategoryProvider),
        ref.read(getCategoriesProvider),
        ref.read(updateCategoryProvider),
        ref.read(deleteCategoryProvider),
      );
    });
