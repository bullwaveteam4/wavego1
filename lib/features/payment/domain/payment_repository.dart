import '../../../core/utils/result.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/payment_model.dart';
import '../../../shared/models/transaction_model.dart';

/// Contract for payment instruments and payment history.
abstract interface class PaymentRepository {
  Future<Result<List<SavedCard>>> getSavedCards();

  Future<Result<SavedCard>> addCard({
    required String holderName,
    required String number,
    required String expiry,
    required String cvv,
    PaymentMethod method,
  });

  Future<Result<void>> removeCard(String cardId);

  Future<Result<List<TransactionModel>>> getPaymentHistory();

  /// Processes a (mock) payment and returns the recorded transaction.
  Future<Result<TransactionModel>> pay({
    required double amount,
    required PaymentMethod method,
    required String description,
  });
}
