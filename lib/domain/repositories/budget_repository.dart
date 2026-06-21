import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/budget.dart';

abstract class BudgetRepository {
  Future<Either<Failure, int>> setBudget(BudgetEntity budget);
  Future<Either<Failure, List<BudgetEntity>>> getBudgets();
  Future<Either<Failure, int>> deleteBudget(int id);
}
