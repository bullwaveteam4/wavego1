import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum AppButtonVariant { primary, secondary, outline, text }

/// A reusable button with built-in loading state, optional icon and variants.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final bool disabled = onPressed == null || isLoading;
    final Widget child = isLoading
        ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    final ButtonStyle defaultStyle = ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      elevation: 4,
      shadowColor: AppColors.primary.withAlpha((0.18 * 255).round()),
    );

    final Widget button = switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
          style: defaultStyle,
          onPressed: disabled ? null : onPressed,
          child: child,
        ),
      AppButtonVariant.secondary => ElevatedButton(
          style: defaultStyle.copyWith(
            backgroundColor:
                WidgetStateProperty.all<Color>(AppColors.secondaryDark),
            foregroundColor:
                WidgetStateProperty.all<Color>(AppColors.primaryDark),
            elevation: WidgetStateProperty.all<double>(0),
          ),
          onPressed: disabled ? null : onPressed,
          child: child,
        ),
      AppButtonVariant.outline => OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primaryDark,
            side: BorderSide(color: AppColors.primaryDark.withAlpha(60)),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: disabled ? null : onPressed,
          child: child,
        ),
      AppButtonVariant.text => TextButton(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primaryDark,
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
          onPressed: disabled ? null : onPressed,
          child: child,
        ),
    };

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
