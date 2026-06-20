import '../../../core/error/failures.dart';
import '../../../core/utils/result.dart';
import '../../../shared/mock/mock_data.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/transaction_model.dart';
import '../../../shared/models/wallet_model.dart';
import '../domain/wallet_repository.dart';

/// Mock implementation of [WalletRepository] with an in-memory balance.
class MockWalletRepository implements WalletRepository {
  static const Duration _latency = Duration(milliseconds: 600);

  WalletModel _wallet = MockData.wallet;
  final List<TransactionModel> _transactions = MockData.transactions();

  static final List<CouponModel> _coupons = <CouponModel>[
    CouponModel(
      code: 'WAVE50',
      title: '50% off your next ride',
      description: 'Up to ₹100 off. Valid on all ride types.',
      discountPercent: 50,
      expiresAt: DateTime.now().add(const Duration(days: 7)),
    ),
    CouponModel(
      code: 'WEEKEND20',
      title: '20% weekend saver',
      description: 'Save on weekend rides up to ₹60.',
      discountPercent: 20,
      expiresAt: DateTime.now().add(const Duration(days: 14)),
    ),
  ];

  @override
  Future<Result<WalletModel>> getWallet() async =>
      Future<Result<WalletModel>>.delayed(
        _latency,
        () => Success<WalletModel>(_wallet),
      );

  @override
  Future<Result<WalletModel>> addMoney({
    required double amount,
    required PaymentMethod method,
  }) async {
    if (amount <= 0) {
      return const Error<WalletModel>(
          ValidationFailure('Enter a valid amount.'));
    }
    _wallet = _wallet.copyWith(balance: _wallet.balance + amount);
    _transactions.insert(
      0,
      TransactionModel(
        id: 'txn_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Wallet top-up',
        amount: amount,
        type: TransactionType.credit,
        method: method,
        createdAt: DateTime.now(),
      ),
    );
    return Future<Result<WalletModel>>.delayed(
      _latency,
      () => Success<WalletModel>(_wallet),
    );
  }

  @override
  Future<Result<List<TransactionModel>>> getTransactions() async =>
      Future<Result<List<TransactionModel>>>.delayed(
        _latency,
        () => Success<List<TransactionModel>>(
            List<TransactionModel>.unmodifiable(_transactions)),
      );

  @override
  Future<Result<List<TransactionModel>>> getCashbackHistory() async =>
      Future<Result<List<TransactionModel>>>.delayed(
        _latency,
        () => Success<List<TransactionModel>>(
          _transactions.where((TransactionModel t) => t.isCashback).toList(),
        ),
      );

  @override
  Future<Result<List<CouponModel>>> getCoupons() async =>
      Future<Result<List<CouponModel>>>.delayed(
        _latency,
        () => Success<List<CouponModel>>(_coupons),
      );
}
