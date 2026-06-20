import '../../../core/error/failures.dart';
import '../../../core/utils/result.dart';
import '../../../shared/mock/mock_data.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/payment_model.dart';
import '../../../shared/models/transaction_model.dart';
import '../domain/payment_repository.dart';

/// Mock implementation of [PaymentRepository].
class MockPaymentRepository implements PaymentRepository {
  static const Duration _latency = Duration(milliseconds: 600);

  final List<SavedCard> _cards = List<SavedCard>.from(MockData.savedCards);
  final List<TransactionModel> _history = MockData.transactions();

  @override
  Future<Result<List<SavedCard>>> getSavedCards() async =>
      Future<Result<List<SavedCard>>>.delayed(
        _latency,
        () => Success<List<SavedCard>>(List<SavedCard>.unmodifiable(_cards)),
      );

  @override
  Future<Result<SavedCard>> addCard({
    required String holderName,
    required String number,
    required String expiry,
    required String cvv,
    PaymentMethod method = PaymentMethod.creditCard,
  }) async {
    final String digits = number.replaceAll(RegExp(r'\s+'), '');
    if (digits.length < 12 || digits.length > 19) {
      return const Error<SavedCard>(
          ValidationFailure('Enter a valid card number.'));
    }
    if (cvv.length < 3) {
      return const Error<SavedCard>(ValidationFailure('Enter a valid CVV.'));
    }
    final SavedCard card = SavedCard(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      holderName: holderName,
      last4: digits.substring(digits.length - 4),
      brand: _detectBrand(digits),
      expiry: expiry,
      method: method,
      isDefault: _cards.isEmpty,
    );
    _cards.add(card);
    return Future<Result<SavedCard>>.delayed(
      _latency,
      () => Success<SavedCard>(card),
    );
  }

  @override
  Future<Result<void>> removeCard(String cardId) async {
    _cards.removeWhere((SavedCard c) => c.id == cardId);
    return Future<Result<void>>.delayed(
      _latency,
      () => const Success<void>(null),
    );
  }

  @override
  Future<Result<List<TransactionModel>>> getPaymentHistory() async =>
      Future<Result<List<TransactionModel>>>.delayed(
        _latency,
        () => Success<List<TransactionModel>>(
            List<TransactionModel>.unmodifiable(_history)),
      );

  @override
  Future<Result<TransactionModel>> pay({
    required double amount,
    required PaymentMethod method,
    required String description,
  }) async {
    final TransactionModel txn = TransactionModel(
      id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
      title: description,
      amount: amount,
      type: TransactionType.debit,
      method: method,
      createdAt: DateTime.now(),
    );
    _history.insert(0, txn);
    return Future<Result<TransactionModel>>.delayed(
      _latency,
      () => Success<TransactionModel>(txn),
    );
  }

  String _detectBrand(String digits) {
    if (digits.startsWith('4')) return 'Visa';
    if (digits.startsWith('5')) return 'Mastercard';
    if (digits.startsWith('6')) return 'RuPay';
    if (digits.startsWith('3')) return 'Amex';
    return 'Card';
  }
}
