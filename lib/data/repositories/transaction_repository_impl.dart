import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final LocalDataSource localDataSource;

  TransactionRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, int>> addTransaction(
    TransactionEntity transaction,
  ) async {
    try {
      final transactionModel = TransactionModel(
        id: transaction.id,
        amount: transaction.amount,
        type: transaction.type,
        categoryId: transaction.categoryId,
        walletId: transaction.walletId,
        date: transaction.date,
        note: transaction.note,
        isRecurring: transaction.isRecurring,
        createdAt: transaction.createdAt,
      );
      final id = await localDataSource.addTransaction(transactionModel);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure('Failed to add transaction: $e'));
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactions() async {
    try {
      final models = await localDataSource.getTransactions();
      final entities = models
          .map(
            (model) => TransactionEntity(
              id: model.id,
              amount: model.amount,
              type: model.type,
              categoryId: model.categoryId,
              walletId: model.walletId,
              date: model.date,
              note: model.note,
              isRecurring: model.isRecurring,
              createdAt: model.createdAt,
            ),
          )
          .toList();
      return Right(entities);
    } catch (e) {
      return Left(DatabaseFailure('Failed to get transactions: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> updateTransaction(
    TransactionEntity transaction,
  ) async {
    try {
      final transactionModel = TransactionModel(
        id: transaction.id,
        amount: transaction.amount,
        type: transaction.type,
        categoryId: transaction.categoryId,
        walletId: transaction.walletId,
        date: transaction.date,
        note: transaction.note,
        isRecurring: transaction.isRecurring,
        createdAt: transaction.createdAt,
      );
      final id = await localDataSource.updateTransaction(transactionModel);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update transaction: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> deleteTransaction(int id) async {
    try {
      final result = await localDataSource.deleteTransaction(id);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete transaction: $e'));
    }
  }
}
