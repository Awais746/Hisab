import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/wallet.dart';

abstract class WalletRepository {
  Future<Either<Failure, int>> addWallet(WalletEntity wallet);
  Future<Either<Failure, List<WalletEntity>>> getWallets();
  Future<Either<Failure, int>> updateWallet(WalletEntity wallet);
  Future<Either<Failure, int>> deleteWallet(int id);
}
