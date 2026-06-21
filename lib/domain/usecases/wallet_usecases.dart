import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/wallet.dart';
import '../repositories/wallet_repository.dart';

class AddWallet {
  final WalletRepository repository;
  AddWallet(this.repository);

  Future<Either<Failure, int>> call(WalletEntity wallet) async {
    return await repository.addWallet(wallet);
  }
}

class GetWallets {
  final WalletRepository repository;
  GetWallets(this.repository);

  Future<Either<Failure, List<WalletEntity>>> call() async {
    return await repository.getWallets();
  }
}

class UpdateWallet {
  final WalletRepository repository;
  UpdateWallet(this.repository);

  Future<Either<Failure, int>> call(WalletEntity wallet) async {
    return await repository.updateWallet(wallet);
  }
}

class DeleteWallet {
  final WalletRepository repository;
  DeleteWallet(this.repository);

  Future<Either<Failure, int>> call(int id) async {
    return await repository.deleteWallet(id);
  }
}
