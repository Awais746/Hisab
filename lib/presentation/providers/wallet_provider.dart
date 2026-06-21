import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/usecases/wallet_usecases.dart';
import 'providers.dart';

class WalletState {
  final List<WalletEntity> wallets;
  final bool isLoading;
  final String? error;

  WalletState({this.wallets = const [], this.isLoading = false, this.error});

  WalletState copyWith({
    List<WalletEntity>? wallets,
    bool? isLoading,
    String? error,
  }) {
    return WalletState(
      wallets: wallets ?? this.wallets,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class WalletNotifier extends StateNotifier<WalletState> {
  final AddWallet _addWallet;
  final GetWallets _getWallets;
  final UpdateWallet _updateWallet;
  final DeleteWallet _deleteWallet;

  WalletNotifier(
    this._addWallet,
    this._getWallets,
    this._updateWallet,
    this._deleteWallet,
  ) : super(WalletState()) {
    loadWallets();
  }

  Future<void> loadWallets() async {
    state = state.copyWith(isLoading: true);
    final result = await _getWallets();
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (wallets) => state = state.copyWith(isLoading: false, wallets: wallets),
    );
  }

  Future<void> addWallet(WalletEntity wallet) async {
    state = state.copyWith(isLoading: true);
    final result = await _addWallet(wallet);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (success) => loadWallets(),
    );
  }

  Future<void> updateWallet(WalletEntity wallet) async {
    state = state.copyWith(isLoading: true);
    final result = await _updateWallet(wallet);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (success) => loadWallets(),
    );
  }

  Future<void> deleteWallet(int id) async {
    state = state.copyWith(isLoading: true);
    final result = await _deleteWallet(id);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (success) => loadWallets(),
    );
  }
}

final walletNotifierProvider =
    StateNotifierProvider<WalletNotifier, WalletState>((ref) {
      return WalletNotifier(
        ref.read(addWalletProvider),
        ref.read(getWalletsProvider),
        ref.read(updateWalletProvider),
        ref.read(deleteWalletProvider),
      );
    });
