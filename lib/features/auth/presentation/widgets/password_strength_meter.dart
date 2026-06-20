import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';

/// A visual meter reflecting password strength using [Validators.passwordStrength].
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final double strength = Validators.passwordStrength(password);
    final (Color color, String label) = switch (strength) {
      >= 0.8 => (AppColors.success, 'Strong'),
      >= 0.6 => (AppColors.info, 'Good'),
      >= 0.4 => (AppColors.warning, 'Fair'),
      > 0.0 => (AppColors.error, 'Weak'),
      _ => (AppColors.lightOnSurfaceVariant, ''),
    };

    return Row(
      children: <Widget>[
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: password.isEmpty ? 0 : strength,
              minHeight: 6,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        if (label.isNotEmpty) ...<Widget>[
          const SizedBox(width: 12),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ],
    );
  }
}
