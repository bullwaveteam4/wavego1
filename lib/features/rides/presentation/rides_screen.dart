import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failures.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/skeletons.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/ride_model.dart';
import '../../../shared/widgets/ride_category_icon.dart';
import 'providers/ride_history_provider.dart';

class RidesScreen extends ConsumerWidget {
  const RidesScreen({super.key});

  Color _statusColor(RideStatus status) => switch (status) {
        RideStatus.tripCompleted => AppColors.success,
        RideStatus.cancelled => AppColors.error,
        _ => AppColors.warning,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(rideHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Your rides')),
      body: history.when(
        loading: () => const SkeletonList(),
        error: (Object e, _) => ErrorView(
          failure: asFailure(e),
          onRetry: () => ref.invalidate(rideHistoryProvider),
        ),
        data: (List<RideModel> rides) {
          if (rides.isEmpty) {
            return const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No rides yet',
              message: 'Your completed and cancelled trips will appear here.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(rideHistoryProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: rides.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, int i) {
                final RideModel r = rides[i];
                return AppCard(
                  child: Row(
                    children: <Widget>[
                      CircleAvatar(
                        backgroundColor:
                            AppColors.primary.withAlpha((0.1 * 255).round()),
                        child: Icon(iconForCategory(r.category),
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(r.destination.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    Theme.of(context).textTheme.titleSmall),
                            Text(Formatters.dateTime(r.createdAt),
                                style:
                                    Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _statusColor(r.status)
                                  .withAlpha((0.12 * 255).round()),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                r.status.label,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: _statusColor(r.status)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        r.status == RideStatus.cancelled
                            ? '—'
                            : Formatters.currency(r.fare),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
