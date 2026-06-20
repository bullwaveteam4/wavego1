import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/fare_estimate.dart';
import '../../../../shared/models/location_model.dart';
import '../../../../shared/models/ride_model.dart';
import '../../../rides/domain/ride_repository.dart';

/// Steps of the booking funnel.
enum BookingStep {
  selectPickup,
  selectDestination,
  selectRideType,
  fareEstimate,
  confirm,
  tracking,
  completed,
}

class BookingState extends Equatable {
  const BookingState({
    this.step = BookingStep.selectPickup,
    this.pickup,
    this.destination,
    this.category = RideCategory.mini,
    this.estimates = const <FareEstimate>[],
    this.selectedEstimate,
    this.paymentMethod = PaymentMethod.cash,
    this.ride,
    this.isLoading = false,
    this.failure,
  });

  final BookingStep step;
  final PlaceModel? pickup;
  final PlaceModel? destination;
  final RideCategory category;
  final List<FareEstimate> estimates;
  final FareEstimate? selectedEstimate;
  final PaymentMethod paymentMethod;
  final RideModel? ride;
  final bool isLoading;
  final Failure? failure;

  bool get canEstimate => pickup != null && destination != null;

  BookingState copyWith({
    BookingStep? step,
    PlaceModel? pickup,
    PlaceModel? destination,
    RideCategory? category,
    List<FareEstimate>? estimates,
    FareEstimate? selectedEstimate,
    PaymentMethod? paymentMethod,
    RideModel? ride,
    bool? isLoading,
    Failure? failure,
    bool clearFailure = false,
  }) =>
      BookingState(
        step: step ?? this.step,
        pickup: pickup ?? this.pickup,
        destination: destination ?? this.destination,
        category: category ?? this.category,
        estimates: estimates ?? this.estimates,
        selectedEstimate: selectedEstimate ?? this.selectedEstimate,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        ride: ride ?? this.ride,
        isLoading: isLoading ?? this.isLoading,
        failure: clearFailure ? null : (failure ?? this.failure),
      );

  @override
  List<Object?> get props => <Object?>[
        step,
        pickup,
        destination,
        category,
        estimates,
        selectedEstimate,
        paymentMethod,
        ride,
        isLoading,
        failure,
      ];
}

final bookingProvider =
    NotifierProvider<BookingNotifier, BookingState>(BookingNotifier.new);

class BookingNotifier extends Notifier<BookingState> {
  late final RideRepository _repo = ref.read(rideRepositoryProvider);
  StreamSubscription<RideModel>? _trackSub;

  @override
  BookingState build() {
    ref.onDispose(() => _trackSub?.cancel());
    return const BookingState();
  }

  void setPickup(PlaceModel place) =>
      state = state.copyWith(pickup: place, step: BookingStep.selectDestination);

  void setDestination(PlaceModel place) =>
      state = state.copyWith(destination: place);

  void goToStep(BookingStep step) => state = state.copyWith(step: step);

  void setPaymentMethod(PaymentMethod method) =>
      state = state.copyWith(paymentMethod: method);

  /// Fetches fare estimates for all ride categories.
  Future<void> loadEstimates() async {
    if (!state.canEstimate) return;
    state = state.copyWith(isLoading: true, clearFailure: true);
    final Result<List<FareEstimate>> result = await _repo.estimateFares(
      pickup: state.pickup!,
      destination: state.destination!,
    );
    result.when(
      success: (List<FareEstimate> estimates) {
        final FareEstimate selected = estimates.firstWhere(
          (FareEstimate e) => e.category == state.category,
          orElse: () => estimates.first,
        );
        state = state.copyWith(
          isLoading: false,
          estimates: estimates,
          selectedEstimate: selected,
          step: BookingStep.fareEstimate,
        );
      },
      failure: (Failure failure) =>
          state = state.copyWith(isLoading: false, failure: failure),
    );
  }

  void selectCategory(RideCategory category) {
    final Iterable<FareEstimate> matches =
        state.estimates.where((FareEstimate e) => e.category == category);
    state = state.copyWith(
      category: category,
      selectedEstimate: matches.isEmpty ? state.selectedEstimate : matches.first,
    );
  }

  /// Confirms the booking and immediately starts live tracking.
  Future<bool> confirmBooking() async {
    if (state.selectedEstimate == null || !state.canEstimate) return false;
    state = state.copyWith(isLoading: true, clearFailure: true);
    final Result<RideModel> result = await _repo.createBooking(
      pickup: state.pickup!,
      destination: state.destination!,
      category: state.category,
      paymentMethod: state.paymentMethod,
      estimate: state.selectedEstimate!,
    );
    return result.when(
      success: (RideModel ride) {
        state = state.copyWith(
          isLoading: false,
          ride: ride,
          step: BookingStep.tracking,
        );
        _startTracking(ride);
        return true;
      },
      failure: (Failure failure) {
        state = state.copyWith(isLoading: false, failure: failure);
        return false;
      },
    );
  }

  void _startTracking(RideModel ride) {
    _trackSub?.cancel();
    _trackSub = _repo.trackRide(ride).listen((RideModel update) {
      final BookingStep step = update.status == RideStatus.tripCompleted
          ? BookingStep.completed
          : BookingStep.tracking;
      state = state.copyWith(ride: update, step: step);
    });
  }

  Future<void> cancelRide() async {
    _trackSub?.cancel();
    final RideModel? ride = state.ride;
    if (ride != null) await _repo.cancelRide(ride.id);
    state = state.copyWith(
      ride: ride?.copyWith(status: RideStatus.cancelled),
    );
  }

  Future<void> rateRide(double rating) async {
    final RideModel? ride = state.ride;
    if (ride == null) return;
    final Result<RideModel> result =
        await _repo.rateRide(ride: ride, rating: rating);
    result.when(
      success: (RideModel rated) => state = state.copyWith(ride: rated),
      failure: (_) {},
    );
  }

  /// Resets the funnel for a brand-new booking.
  void reset() {
    _trackSub?.cancel();
    state = const BookingState();
  }
}
