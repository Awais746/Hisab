import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/budget_model.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  final LocalDataSource localDataSource;

  BudgetRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, int>> setBudget(BudgetEntity budget) async {
    try {
      final budgetModel = BudgetModel(
        id: budget.id,
        categoryId: budget.categoryId,
        limitAmount: budget.limitAmount,
        month: budget.month,
        year: budget.year,
      );
      final id = await localDataSource.setBudget(budgetModel);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure('Failed to set budget: $e'));
    }
  }

  @override
  Future<Either<Failure, List<BudgetEntity>>> getBudgets() async {
    try {
      final models = await localDataSource.getBudgets();
      final entities = models
          .map(
            (model) => BudgetEntity(
              id: model.id,
              categoryId: model.categoryId,
              limitAmount: model.limitAmount,
              month: model.month,
              year: model.year,
            ),
          )
          .toList();
      return Right(entities);
    } catch (e) {
      return Left(DatabaseFailure('Failed to get budgets: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> deleteBudget(int id) async {
    try {
      final result = await localDataSource.deleteBudget(id);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete budget: $e'));
    }
  }
}
