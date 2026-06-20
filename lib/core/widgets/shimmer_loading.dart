import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Wraps children in a theme-aware shimmer effect.
class ShimmerLoading extends StatelessWidget {
  const ShimmerLoading({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: dark ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0),
      highlightColor: dark ? const Color(0xFF374151) : const Color(0xFFF1F5F9),
      child: child,
    );
  }
}

/// A single shimmering placeholder block.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.height = 16,
    this.width = double.infinity,
    this.radius = 8,
  });

  final double height;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
