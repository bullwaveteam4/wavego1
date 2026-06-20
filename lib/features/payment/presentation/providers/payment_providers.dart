import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/payment_model.dart';
import '../../../../shared/models/transaction_model.dart';
import '../../domain/payment_repository.dart';

final savedCardsProvider =
    AsyncNotifierProvider<SavedCardsNotifier, List<SavedCard>>(
        SavedCardsNotifier.new);

class SavedCardsNotifier extends AsyncNotifier<List<SavedCard>> {
  PaymentRepository get _repo => ref.read(paymentRepositoryProvider);

  @override
  Future<List<SavedCard>> build() => _fetch();

  Future<List<SavedCard>> _fetch() async {
    final Result<List<SavedCard>> result = await _repo.getSavedCards();
    return result.when(
      success: (List<SavedCard> c) => c,
      failure: (Failure f) => throw f,
    );
  }

  Future<bool> addCard({
    required String holderName,
    required String number,
    required String expiry,
    required String cvv,
    PaymentMethod method = PaymentMethod.creditCard,
  }) async {
    final Result<SavedCard> result = await _repo.addCard(
      holderName: holderName,
      number: number,
      expiry: expiry,
      cvv: cvv,
      method: method,
    );
    return result.when(
      success: (_) async {
        state = await AsyncValue.guard(_fetch);
        return true;
      },
      failure: (_) => false,
    );
  }

  Future<void> removeCard(String id) async {
    await _repo.removeCard(id);
    state = await AsyncValue.guard(_fetch);
  }
}

final paymentHistoryProvider =
    FutureProvider<List<TransactionModel>>((ref) async {
  final Result<List<TransactionModel>> result =
      await ref.watch(paymentRepositoryProvider).getPaymentHistory();
  return result.when(
    success: (List<TransactionModel> t) => t,
    failure: (Failure f) => throw f,
  );
});
