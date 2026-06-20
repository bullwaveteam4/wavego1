import '../../../core/utils/result.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/transaction_model.dart';
import '../../../shared/models/wallet_model.dart';

/// Contract for wallet operations.
abstract interface class WalletRepository {
  Future<Result<WalletModel>> getWallet();

  Future<Result<WalletModel>> addMoney({
    required double amount,
    required PaymentMethod method,
  });

  Future<Result<List<TransactionModel>>> getTransactions();

  Future<Result<List<TransactionModel>>> getCashbackHistory();

  Future<Result<List<CouponModel>>> getCoupons();
}
