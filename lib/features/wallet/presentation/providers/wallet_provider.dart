import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/transaction_model.dart';
import '../../../../shared/models/wallet_model.dart';
import '../../domain/wallet_repository.dart';

final walletProvider =
    AsyncNotifierProvider<WalletNotifier, WalletModel>(WalletNotifier.new);

class WalletNotifier extends AsyncNotifier<WalletModel> {
  WalletRepository get _repo => ref.read(walletRepositoryProvider);

  @override
  Future<WalletModel> build() async {
    final Result<WalletModel> result = await _repo.getWallet();
    return result.when(
      success: (WalletModel w) => w,
      failure: (Failure f) => throw f,
    );
  }

  Future<bool> addMoney(double amount, PaymentMethod method) async {
    final Result<WalletModel> result =
        await _repo.addMoney(amount: amount, method: method);
    return result.when(
      success: (WalletModel w) {
        state = AsyncData<WalletModel>(w);
        ref.invalidate(transactionsProvider);
        return true;
      },
      failure: (Failure _) => false,
    );
  }
}

final transactionsProvider =
    FutureProvider<List<TransactionModel>>((ref) async {
  final Result<List<TransactionModel>> result =
      await ref.watch(walletRepositoryProvider).getTransactions();
  return result.when(
    success: (List<TransactionModel> t) => t,
    failure: (Failure f) => throw f,
  );
});

final cashbackHistoryProvider =
    FutureProvider<List<TransactionModel>>((ref) async {
  final Result<List<TransactionModel>> result =
      await ref.watch(walletRepositoryProvider).getCashbackHistory();
  return result.when(
    success: (List<TransactionModel> t) => t,
    failure: (Failure f) => throw f,
  );
});

final couponsProvider = FutureProvider<List<CouponModel>>((ref) async {
  final Result<List<CouponModel>> result =
      await ref.watch(walletRepositoryProvider).getCoupons();
  return result.when(
    success: (List<CouponModel> c) => c,
    failure: (Failure f) => throw f,
  );
});
