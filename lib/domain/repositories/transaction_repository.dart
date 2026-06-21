import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/transaction.dart';

abstract class TransactionRepository {
  Future<Either<Failure, int>> addTransaction(TransactionEntity transaction);
  Future<Either<Failure, List<TransactionEntity>>> getTransactions();
  Future<Either<Failure, int>> updateTransaction(TransactionEntity transaction);
  Future<Either<Failure, int>> deleteTransaction(int id);
}
