import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/wallet_model.dart';

class WalletRepositoryImpl implements WalletRepository {
  final LocalDataSource localDataSource;

  WalletRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, int>> addWallet(WalletEntity wallet) async {
    try {
      final walletModel = WalletModel(
        id: wallet.id,
        name: wallet.name,
        balance: wallet.balance,
        type: wallet.type,
      );
      final id = await localDataSource.addWallet(walletModel);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure('Failed to add wallet: $e'));
    }
  }

  @override
  Future<Either<Failure, List<WalletEntity>>> getWallets() async {
    try {
      final models = await localDataSource.getWallets();
      final entities = models
          .map(
            (model) => WalletEntity(
              id: model.id,
              name: model.name,
              balance: model.balance,
              type: model.type,
            ),
          )
          .toList();
      return Right(entities);
    } catch (e) {
      return Left(DatabaseFailure('Failed to get wallets: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> updateWallet(WalletEntity wallet) async {
    try {
      final walletModel = WalletModel(
        id: wallet.id,
        name: wallet.name,
        balance: wallet.balance,
        type: wallet.type,
      );
      final id = await localDataSource.updateWallet(walletModel);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update wallet: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> deleteWallet(int id) async {
    try {
      final result = await localDataSource.deleteWallet(id);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete wallet: $e'));
    }
  }
}
