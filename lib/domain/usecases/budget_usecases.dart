import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/budget.dart';
import '../repositories/budget_repository.dart';

class SetBudget {
  final BudgetRepository repository;
  SetBudget(this.repository);

  Future<Either<Failure, int>> call(BudgetEntity budget) async {
    return await repository.setBudget(budget);
  }
}

class GetBudgets {
  final BudgetRepository repository;
  GetBudgets(this.repository);

  Future<Either<Failure, List<BudgetEntity>>> call() async {
    return await repository.getBudgets();
  }
}

class DeleteBudget {
  final BudgetRepository repository;
  DeleteBudget(this.repository);

  Future<Either<Failure, int>> call(int id) async {
    return await repository.deleteBudget(id);
  }
}
