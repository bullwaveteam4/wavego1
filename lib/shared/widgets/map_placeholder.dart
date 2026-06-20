import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// A stylised, static "map" used in place of a real Google Map.
///
/// The real maps integration (live location, markers, polyline route) is
/// described in the README; this widget keeps the UI/architecture intact while
/// running fully on mock data.
class MapPlaceholder extends StatelessWidget {
  const MapPlaceholder({
    super.key,
    this.showRoute = false,
    this.driverProgress,
    this.height,
  });

  /// Whether to draw a pickup->destination route line.
  final bool showRoute;

  /// 0..1 progress of the driver marker along the route (for tracking).
  final double? driverProgress;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF0F1A2B) : const Color(0xFFE8EEF7),
      ),
      child: CustomPaint(
        painter: _MapPainter(
          dark: dark,
          showRoute: showRoute,
          driverProgress: driverProgress,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({
    required this.dark,
    required this.showRoute,
    this.driverProgress,
  });

  final bool dark;
  final bool showRoute;
  final double? driverProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint road = Paint()
      ..color = dark ? const Color(0xFF1E2A3D) : const Color(0xFFD2DCEA)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke;

    // Decorative road grid.
    for (double y = 40; y < size.height; y += 70) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 18), road);
    }
    for (double x = 30; x < size.width; x += 90) {
      canvas.drawLine(Offset(x, 0), Offset(x + 14, size.height), road);
    }

    final Offset pickup = Offset(size.width * 0.22, size.height * 0.72);
    final Offset dest = Offset(size.width * 0.78, size.height * 0.28);

    if (showRoute) {
      final Paint route = Paint()
        ..color = AppColors.primary
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final Path path = Path()
        ..moveTo(pickup.dx, pickup.dy)
        ..quadraticBezierTo(
            size.width * 0.5, size.height * 0.75, dest.dx, dest.dy);
      canvas.drawPath(path, route);

      _marker(canvas, pickup, AppColors.secondary);
      _marker(canvas, dest, AppColors.primary);

      if (driverProgress != null) {
        final Offset driver = Offset.lerp(pickup, dest, driverProgress!)!;
        _carMarker(canvas, driver);
      }
    } else {
      _marker(canvas, Offset(size.width * 0.5, size.height * 0.5),
          AppColors.primary);
    }
  }

  void _marker(Canvas canvas, Offset center, Color color) {
    canvas.drawCircle(
      center, 12, Paint()..color = color.withAlpha((0.25 * 255).round()));
    canvas.drawCircle(center, 6, Paint()..color = color);
    canvas.drawCircle(
        center, 6, Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke);
  }

  void _carMarker(Canvas canvas, Offset center) {
    canvas.drawCircle(
      center, 16, Paint()..color = AppColors.success.withAlpha((0.25 * 255).round()));
    canvas.drawCircle(center, 9, Paint()..color = AppColors.success);
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) =>
      oldDelegate.driverProgress != driverProgress ||
      oldDelegate.showRoute != showRoute ||
      oldDelegate.dark != dark;
}
