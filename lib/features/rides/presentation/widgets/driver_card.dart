import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../shared/models/driver_model.dart';

/// Displays the assigned driver: photo, rating, vehicle and call/chat actions.
class DriverCard extends StatelessWidget {
  const DriverCard({
    super.key,
    required this.driver,
    this.otp,
    this.onCall,
    this.onChat,
  });

  final DriverModel driver;
  final String? otp;
  final VoidCallback? onCall;
  final VoidCallback? onChat;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 28,
                backgroundImage: NetworkImage(driver.photoUrl),
                onBackgroundImageError: (error, stack) {},
                child: const SizedBox.shrink(),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(driver.name, style: text.titleMedium),
                    Row(
                      children: <Widget>[
                        const Icon(Icons.star_rounded,
                            size: 16, color: AppColors.warning),
                        const SizedBox(width: 4),
                        Text('${driver.rating} · ${driver.totalTrips} trips',
                            style: text.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(driver.vehicle.plateNumber, style: text.titleSmall),
                  Text(
                    '${driver.vehicle.color} ${driver.vehicle.model}',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          if (otp != null) ...<Widget>[
            const SizedBox(height: 14),
              Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha((0.08 * 255).round()),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text('Share OTP with driver', style: text.bodyMedium),
                  Text(
                    otp!,
                    style: text.titleMedium?.copyWith(
                        color: AppColors.primary,
                        letterSpacing: 4,
                        fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCall,
                  icon: const Icon(Icons.phone_rounded),
                  label: const Text('Call'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onChat,
                  icon: const Icon(Icons.chat_bubble_outline_rounded),
                  label: const Text('Chat'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
