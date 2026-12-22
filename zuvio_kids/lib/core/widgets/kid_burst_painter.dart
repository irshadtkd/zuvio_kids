import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Paints a ring of little stars and dots flying out from [center].
/// Layer: Core Widget
class KidBurstPainter extends CustomPainter {
  const KidBurstPainter({
    required this.animation,
    required this.colors,
    required this.radius,
    this.center,
  }) : super(repaint: animation);

  static const int _pieceCount = 10;

  final Animation<double> animation;
  final List<Color> colors;
  final double radius;

  /// Defaults to the middle of the canvas.
  final Offset? center;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t <= 0 || t >= 1) return;

    final origin = center ?? size.center(Offset.zero);
    final distance = radius * Curves.easeOut.transform(t);
    final pieceSize = radius * 0.16 * (1 - t);
    final paint = Paint();

    for (var i = 0; i < _pieceCount; i++) {
      final angle = i * 2 * math.pi / _pieceCount + 0.3;
      final reach = i.isEven ? distance : distance * 0.7;
      final position =
          origin + Offset(math.cos(angle) * reach, math.sin(angle) * reach);
      paint.color = colors[i % colors.length].withValues(alpha: 1 - t);

      if (i.isEven) {
        canvas.drawPath(_star(position, pieceSize * 1.5, angle + t * 3), paint);
      } else {
        canvas.drawCircle(position, pieceSize * 0.8, paint);
      }
    }
  }

  Path _star(Offset middle, double size, double turn) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final angle = turn + i * math.pi / 5;
      final reach = i.isEven ? size : size * 0.5;
      final x = middle.dx + math.cos(angle) * reach;
      final y = middle.dy + math.sin(angle) * reach;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant KidBurstPainter oldDelegate) =>
      oldDelegate.animation != animation || oldDelegate.center != center;
}
