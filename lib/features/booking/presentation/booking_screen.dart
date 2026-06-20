import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/fare_estimate.dart';
import '../../../shared/models/location_model.dart';
import '../../../shared/widgets/map_placeholder.dart';
import '../../../shared/widgets/ride_category_icon.dart';
import 'providers/booking_provider.dart';
import 'widgets/place_search_sheet.dart';

class BookingScreen extends ConsumerWidget {
  const BookingScreen({super.key});

  Future<void> _pickPickup(BuildContext context, WidgetRef ref) async {
    final PlaceModel? place =
        await PlaceSearchSheet.show(context, 'Choose pickup');
    if (place != null) ref.read(bookingProvider.notifier).setPickup(place);
  }

  Future<void> _pickDestination(BuildContext context, WidgetRef ref) async {
    final PlaceModel? place =
        await PlaceSearchSheet.show(context, 'Where to?');
    if (place != null) {
      ref.read(bookingProvider.notifier).setDestination(place);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BookingState state = ref.watch(bookingProvider);
    final BookingNotifier notifier = ref.read(bookingProvider.notifier);
    final bool showEstimates = state.estimates.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Book a ride')),
      body: Column(
        children: <Widget>[
          SizedBox(
            height: 200,
            width: double.infinity,
            child: MapPlaceholder(showRoute: state.canEstimate),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: <Widget>[
                _TripField(
                  icon: Icons.my_location_rounded,
                  color: AppColors.secondary,
                  label: 'Pickup',
                  value: state.pickup?.title ?? 'Select pickup',
                  onTap: () => _pickPickup(context, ref),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 11),
                  child: SizedBox(
                    height: 24,
                    child: VerticalDivider(width: 2, thickness: 1.5),
                  ),
                ),
                _TripField(
                  icon: Icons.location_on_rounded,
                  color: AppColors.primary,
                  label: 'Destination',
                  value: state.destination?.title ?? 'Select destination',
                  onTap: () => _pickDestination(context, ref),
                ),
                const SizedBox(height: 20),
                if (!showEstimates)
                  AppButton(
                    label: 'See prices',
                    isLoading: state.isLoading,
                    onPressed: state.canEstimate ? notifier.loadEstimates : null,
                  ),
                if (showEstimates) ...<Widget>[
                  Text('Choose your ride',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  ...state.estimates.map((FareEstimate e) => _RideOption(
                        estimate: e,
                        selected: state.category == e.category,
                        onTap: () => notifier.selectCategory(e.category),
                      )),
                  const SizedBox(height: 20),
                  Text('Payment method',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _PaymentSelector(
                    selected: state.paymentMethod,
                    onSelect: notifier.setPaymentMethod,
                  ),
                ],
              ],
            ),
          ),
          if (showEstimates)
            _ConfirmBar(
              estimate: state.selectedEstimate,
              isLoading: state.isLoading,
              onConfirm: () async {
                final bool ok = await notifier.confirmBooking();
                if (ok && context.mounted) {
                  context.pushReplacement(AppRoutes.tracking);
                } else if (context.mounted) {
                  AppSnackbar.show(context, 'Could not create booking',
                      type: SnackType.error);
                }
              },
            ),
        ],
      ),
    );
  }
}

class _TripField extends StatelessWidget {
  const _TripField({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: <Widget>[
            Icon(icon, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  Text(value, style: Theme.of(context).textTheme.titleSmall),
                ],
              ),
            ),
            const Icon(Icons.edit_outlined, size: 18),
          ],
        ),
      ),
    );
  }
}

class _RideOption extends StatelessWidget {
  const _RideOption({
    required this.estimate,
    required this.selected,
    required this.onTap,
  });

  final FareEstimate estimate;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
            child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withAlpha((0.08 * 255).round())
                : scheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : scheme.outline,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(iconForCategory(estimate.category),
                  size: 34, color: AppColors.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(estimate.category.label,
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(width: 8),
                        Icon(Icons.person, size: 14, color: scheme.onSurfaceVariant),
                        Text('${estimate.category.capacity}',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                    Text(
                      '${Formatters.etaMinutes(estimate.etaMinutes)} away · '
                      '${Formatters.distanceKm(estimate.distanceKm)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(Formatters.currency(estimate.total),
                      style: Theme.of(context).textTheme.titleSmall),
                  if (estimate.hasSurge)
                    Text('${estimate.surgeMultiplier}x surge',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.warning)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentSelector extends StatelessWidget {
  const _PaymentSelector({required this.selected, required this.onSelect});

  final PaymentMethod selected;
  final ValueChanged<PaymentMethod> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: PaymentMethod.values.map((PaymentMethod m) {
        final bool isSelected = m == selected;
        return ChoiceChip(
          label: Text(m.label),
          selected: isSelected,
          onSelected: (_) => onSelect(m),
        );
      }).toList(),
    );
  }
}

class _ConfirmBar extends StatelessWidget {
  const _ConfirmBar({
    required this.estimate,
    required this.isLoading,
    required this.onConfirm,
  });

  final FareEstimate? estimate;
  final bool isLoading;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withAlpha((0.06 * 255).round()),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: <Widget>[
            if (estimate != null) ...<Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Total fare',
                      style: Theme.of(context).textTheme.bodySmall),
                  Text(Formatters.currency(estimate!.total),
                      style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
              const SizedBox(width: 16),
            ],
            Expanded(
              child: AppButton(
                label: 'Confirm booking',
                isLoading: isLoading,
                onPressed: onConfirm,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
