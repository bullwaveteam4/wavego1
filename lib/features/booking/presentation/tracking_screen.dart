import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/ride_model.dart';
import '../../../shared/widgets/map_placeholder.dart';
import '../../rides/presentation/widgets/driver_card.dart';
import 'providers/booking_provider.dart';

class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({super.key});

  double? _progressFor(RideStatus status) => switch (status) {
        RideStatus.driverAssigned => 0.1,
        RideStatus.driverArriving => 0.35,
        RideStatus.tripStarted => 0.7,
        RideStatus.tripCompleted => 1.0,
        _ => null,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BookingState state = ref.watch(bookingProvider);
    final RideModel? ride = state.ride;
    final BookingNotifier notifier = ref.read(bookingProvider.notifier);

    if (ride == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final bool completed = ride.status == RideStatus.tripCompleted;
    final bool cancellable = ride.status == RideStatus.driverAssigned ||
        ride.status == RideStatus.driverArriving ||
        ride.status == RideStatus.searching;

    return PopScope(
      canPop: completed || ride.status == RideStatus.cancelled,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Your ride'),
          automaticallyImplyLeading:
              completed || ride.status == RideStatus.cancelled,
        ),
        body: Column(
          children: <Widget>[
            SizedBox(
              height: 240,
              width: double.infinity,
              child: MapPlaceholder(
                showRoute: true,
                driverProgress: _progressFor(ride.status),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: <Widget>[
                  _StatusBanner(status: ride.status, eta: ride.etaMinutes),
                  const SizedBox(height: 16),
                  if (ride.driver != null && !completed)
                    DriverCard(
                      driver: ride.driver!,
                      otp: ride.status == RideStatus.driverArriving ||
                              ride.status == RideStatus.driverAssigned
                          ? ride.otp
                          : null,
                      onCall: () => AppSnackbar.show(
                          context, 'Calling ${ride.driver!.name}…'),
                      onChat: () => AppSnackbar.show(
                          context, 'Opening chat with ${ride.driver!.name}…'),
                    ),
                  if (completed) _CompletedCard(ride: ride, notifier: notifier),
                  const SizedBox(height: 16),
                  _TripSummary(ride: ride),
                ],
              ),
            ),
            if (cancellable)
              Padding(
                padding: const EdgeInsets.all(20),
                child: AppButton(
                  label: 'Cancel ride',
                  variant: AppButtonVariant.outline,
                  onPressed: () async {
                    await notifier.cancelRide();
                    if (context.mounted) {
                      AppSnackbar.show(context, 'Ride cancelled');
                    }
                  },
                ),
              ),
            if (ride.status == RideStatus.cancelled)
              Padding(
                padding: const EdgeInsets.all(20),
                child: AppButton(
                  label: 'Back to home',
                  onPressed: () {
                    notifier.reset();
                    context.go(AppRoutes.home);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.status, required this.eta});
  final RideStatus status;
  final int eta;

  @override
  Widget build(BuildContext context) {
    final bool searching = status == RideStatus.searching;
    return Row(
      children: <Widget>[
        if (searching)
          const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          )
        else
          const Icon(Icons.directions_car_rounded, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(status.label,
                  style: Theme.of(context).textTheme.titleMedium),
              if (status.isActive && !searching)
                Text('Arriving in ${Formatters.etaMinutes(eta)}',
                    style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _TripSummary extends StatelessWidget {
  const _TripSummary({required this.ride});
  final RideModel ride;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: <Widget>[
          _row(context, Icons.my_location_rounded, ride.pickup.title,
              AppColors.secondary),
          const Divider(height: 20),
          _row(context, Icons.location_on_rounded, ride.destination.title,
              AppColors.primary),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('${ride.category.label} · ${ride.paymentMethod.label}',
                  style: Theme.of(context).textTheme.bodyMedium),
              Text(Formatters.currency(ride.fare),
                  style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, IconData icon, String text, Color color) {
    return Row(
      children: <Widget>[
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
      ],
    );
  }
}

class _CompletedCard extends ConsumerStatefulWidget {
  const _CompletedCard({required this.ride, required this.notifier});
  final RideModel ride;
  final BookingNotifier notifier;

  @override
  ConsumerState<_CompletedCard> createState() => _CompletedCardState();
}

class _CompletedCardState extends ConsumerState<_CompletedCard> {
  int _rating = 5;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: <Widget>[
          const Icon(Icons.check_circle_rounded,
              color: AppColors.success, size: 48),
          const SizedBox(height: 12),
          Text('Trip completed',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('Hope you enjoyed your ride!',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          Text('Rate your driver',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List<Widget>.generate(
              5,
              (int i) => IconButton(
                onPressed: () => setState(() => _rating = i + 1),
                icon: Icon(
                  i < _rating
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: AppColors.warning,
                  size: 32,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          AppButton(
            label: 'Submit & finish',
            onPressed: () async {
              await widget.notifier.rateRide(_rating.toDouble());
              if (context.mounted) {
                widget.notifier.reset();
                context.go(AppRoutes.home);
              }
            },
          ),
        ],
      ),
    );
  }
}
