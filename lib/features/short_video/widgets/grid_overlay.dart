import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:globilive/firebase_services/providers/camera_state_provider.dart';

class GridOverlay extends StatelessWidget {
  final GridType type;

  const GridOverlay({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _GridPainter(type: type),
    );
  }
}

class _GridPainter extends CustomPainter {
  final GridType type;

  _GridPainter({required this.type});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(
        type == GridType.goldenRatio ? 0.2 : 0.3,
      )
      ..strokeWidth = type == GridType.goldenRatio ? 0.8 : 1.0
      ..style = PaintingStyle.stroke;

    switch (type) {
      case GridType.threeByThree:
        _drawThreeByThreeGrid(canvas, size, paint);
        break;
      case GridType.fourByFour:
        _drawFourByFourGrid(canvas, size, paint);
        break;
      case GridType.goldenRatio:
        _drawGoldenRatioGrid(canvas, size, paint);
        break;
      case GridType.off:
        // No grid to draw
        break;
    }
  }

  void _drawThreeByThreeGrid(Canvas canvas, Size size, Paint paint) {
    // Vertical lines
    for (int i = 1; i < 3; i++) {
      final x = size.width * i / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (int i = 1; i < 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Draw center intersection points
    _drawIntersectionPoints(canvas, size, 3, 3, paint);
  }

  void _drawFourByFourGrid(Canvas canvas, Size size, Paint paint) {
    // Vertical lines
    for (int i = 1; i < 4; i++) {
      final x = size.width * i / 4;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (int i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Draw center intersection points
    _drawIntersectionPoints(canvas, size, 4, 4, paint);
  }

  void _drawGoldenRatioGrid(Canvas canvas, Size size, Paint paint) {
    final goldenRatio = 1.618;

    // Vertical golden ratio lines
    final verticalDivisions = [
      size.width / goldenRatio,
      size.width / (goldenRatio * goldenRatio),
      size.width - size.width / goldenRatio,
      size.width - size.width / (goldenRatio * goldenRatio),
    ];

    for (final x in verticalDivisions) {
      if (x > 0 && x < size.width) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      }
    }

    // Horizontal golden ratio lines
    final horizontalDivisions = [
      size.height / goldenRatio,
      size.height / (goldenRatio * goldenRatio),
      size.height - size.height / goldenRatio,
      size.height - size.height / (goldenRatio * goldenRatio),
    ];

    for (final y in horizontalDivisions) {
      if (y > 0 && y < size.height) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    }

    // Draw golden ratio intersection points
    final intersectionPaint = Paint()
      ..color = Colors.amber.withOpacity(0.6)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    for (final x in verticalDivisions) {
      for (final y in horizontalDivisions) {
        if (x > 0 && x < size.width && y > 0 && y < size.height) {
          canvas.drawPoints(PointMode.points, [
            Offset(x, y),
          ], intersectionPaint);
        }
      }
    }
  }

  void _drawIntersectionPoints(
    Canvas canvas,
    Size size,
    int horizontalDivisions,
    int verticalDivisions,
    Paint paint,
  ) {
    final pointPaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // Draw points at intersections
    for (int i = 1; i < horizontalDivisions; i++) {
      for (int j = 1; j < verticalDivisions; j++) {
        final x = size.width * i / horizontalDivisions;
        final y = size.height * j / verticalDivisions;
        canvas.drawPoints(PointMode.points, [Offset(x, y)], pointPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) {
    return oldDelegate.type != type;
  }
}
