import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class AddTransaction {
  final TransactionRepository repository;
  AddTransaction(this.repository);

  Future<Either<Failure, int>> call(TransactionEntity transaction) async {
    return await repository.addTransaction(transaction);
  }
}

class GetTransactions {
  final TransactionRepository repository;
  GetTransactions(this.repository);

  Future<Either<Failure, List<TransactionEntity>>> call() async {
    return await repository.getTransactions();
  }
}

class UpdateTransaction {
  final TransactionRepository repository;
  UpdateTransaction(this.repository);

  Future<Either<Failure, int>> call(TransactionEntity transaction) async {
    return await repository.updateTransaction(transaction);
  }
}

class DeleteTransaction {
  final TransactionRepository repository;
  DeleteTransaction(this.repository);

  Future<Either<Failure, int>> call(int id) async {
    return await repository.deleteTransaction(id);
  }
}
