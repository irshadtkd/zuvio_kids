import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/utils/kid_motion.dart';

/// What a [KidBuddy] wears on top of its head.
enum KidBuddyStyle {
  roundEars,
  antennae,
  horns,
  hairTuft,
  pointyEars,
  sprout,
  chefHat,
  propellerCap,
}

/// Friendly round monster that blinks, looks around and waves, holding [child]
/// on its tummy.
/// Layer: Core Widget
class KidBuddy extends StatefulWidget {
  const KidBuddy({
    super.key,
    required this.color,
    required this.style,
    required this.size,
    required this.child,
    this.isLaughing = false,
  });

  final Color color;
  final KidBuddyStyle style;
  final double size;
  final Widget child;

  /// Squeezes its eyes shut and opens its mouth wide.
  final bool isLaughing;

  @override
  State<KidBuddy> createState() => _KidBuddyState();
}

class _KidBuddyState extends State<KidBuddy>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
      // Each buddy starts at its own moment, so they don't blink together
      value: widget.style.index / KidBuddyStyle.values.length,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (KidMotion.canLoop(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final tummy = size * 0.44;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _KidBuddyPainter(
                  color: widget.color,
                  style: widget.style,
                  isLaughing: widget.isLaughing,
                  animation: _controller,
                ),
              ),
            ),
          ),
          Positioned(
            left: (size - tummy) / 2,
            top: size * 0.67 - tummy / 2,
            width: tummy,
            height: tummy,
            child: FittedBox(child: widget.child),
          ),
        ],
      ),
    );
  }
}

class _KidBuddyPainter extends CustomPainter {
  const _KidBuddyPainter({
    required this.color,
    required this.style,
    required this.isLaughing,
    required this.animation,
  }) : super(repaint: animation);

  final Color color;
  final KidBuddyStyle style;
  final bool isLaughing;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    _paintBuddy(
      canvas,
      size.shortestSide,
      color,
      Color.lerp(color, Colors.black, 0.18)!,
      style.index,
      animation.value,
      isLaughing: isLaughing,
    );
  }

  @override
  bool shouldRepaint(covariant _KidBuddyPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.style != style ||
      oldDelegate.isLaughing != isLaughing ||
      oldDelegate.animation != animation;
}

Paint _fill(Color color) => Paint()..color = color;

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

void _oval(Canvas canvas, Offset c, double w, double h, Paint paint) {
  canvas.drawOval(Rect.fromCenter(center: c, width: w, height: h), paint);
}

// SCENES

void _triangle(Canvas canvas, Offset a, Offset b, Offset c, Color color) {
  final path = Path();
  path.moveTo(a.dx, a.dy);
  path.lineTo(b.dx, b.dy);
  path.lineTo(c.dx, c.dy);
  path.close();
  canvas.drawPath(path, _fill(color));
}

void _topper(Canvas canvas, double s, Color color, Color dark, int style, double sway) {
  if (style == 0) {
    for (var side = -1; side <= 1; side += 2) {
      canvas.drawCircle(Offset(s * (0.5 + side * 0.27), s * 0.2), s * 0.12, _fill(color));
      canvas.drawCircle(Offset(s * (0.5 + side * 0.27), s * 0.2), s * 0.06, _fill(AppColors.cardPink));
    }
  } else if (style == 1) {
    for (var side = -1; side <= 1; side += 2) {
      final tip = Offset(s * (0.5 + side * 0.2 + sway * 0.03), s * 0.06);
      canvas.drawLine(Offset(s * (0.5 + side * 0.1), s * 0.22), tip, _stroke(dark, s * 0.035));
      canvas.drawCircle(tip, s * 0.055, _fill(AppColors.sceneSun));
    }
  } else if (style == 2) {
    for (var side = -1; side <= 1; side += 2) {
      _triangle(
        canvas,
        Offset(s * (0.5 + side * 0.14), s * 0.2),
        Offset(s * (0.5 + side * 0.33), s * 0.3),
        Offset(s * (0.5 + side * 0.32), s * 0.04),
        AppColors.sceneSunLight,
      );
    }
  } else if (style == 3) {
    for (var i = -1; i <= 1; i++) {
      _oval(
        canvas,
        Offset(s * (0.5 + i * 0.1 + sway * 0.015), s * (0.12 + i * i * 0.04)),
        s * 0.11,
        s * 0.2,
        _fill(dark),
      );
    }
  } else if (style == 4) {
    for (var side = -1; side <= 1; side += 2) {
      _triangle(
        canvas,
        Offset(s * (0.5 + side * 0.1), s * 0.22),
        Offset(s * (0.5 + side * 0.38), s * 0.36),
        Offset(s * (0.5 + side * 0.34), s * 0.05),
        color,
      );
      _triangle(
        canvas,
        Offset(s * (0.5 + side * 0.19), s * 0.2),
        Offset(s * (0.5 + side * 0.33), s * 0.27),
        Offset(s * (0.5 + side * 0.31), s * 0.12),
        AppColors.cardPink,
      );
    }
  } else if (style == 6) {
    for (var i = -1; i <= 1; i++) {
      final puff = Offset(s * (0.5 + i * 0.12), s * (0.1 + i * i * 0.01));
      canvas.drawCircle(puff, s * 0.09, _fill(AppColors.surface));
    }
    canvas.drawRect(
      Rect.fromCenter(center: Offset(s * 0.5, s * 0.17), width: s * 0.3, height: s * 0.1),
      _fill(AppColors.surfaceVariant),
    );
  } else if (style == 7) {
    canvas.drawArc(
      Rect.fromCenter(center: Offset(s * 0.5, s * 0.21), width: s * 0.4, height: s * 0.24),
      math.pi,
      math.pi,
      true,
      _fill(AppColors.numberCoral),
    );
    final tip = Offset(s * 0.5, s * 0.04);
    canvas.drawLine(Offset(s * 0.5, s * 0.1), tip, _stroke(AppColors.navy, s * 0.025));
    // Growing and shrinking looks like spinning from the side
    _oval(canvas, tip, s * (0.08 + 0.26 * sway.abs()), s * 0.05, _fill(AppColors.sceneSun));
  } else {
    final tip = Offset(s * (0.5 + sway * 0.02), s * 0.09);
    canvas.drawLine(Offset(s * 0.5, s * 0.22), tip, _stroke(AppColors.sceneStem, s * 0.035));
    _oval(canvas, Offset(tip.dx - s * 0.08, tip.dy - s * 0.01), s * 0.17, s * 0.09, _fill(AppColors.sceneGrass));
    _oval(canvas, Offset(tip.dx + s * 0.08, tip.dy - s * 0.03), s * 0.17, s * 0.09, _fill(AppColors.sceneGrass));
  }
}

/// Draws the buddy in an [s] by [s] square. [t] runs from 0 to 1.
void _paintBuddy(
  Canvas canvas,
  double s,
  Color color,
  Color dark,
  int style,
  double t, {
  required bool isLaughing,
}) {
  final sway = math.sin(t * 6 * math.pi);
  final look = math.sin(t * 2 * math.pi);

  // Feet
  _oval(canvas, Offset(s * 0.35, s * 0.95), s * 0.22, s * 0.1, _fill(dark));
  _oval(canvas, Offset(s * 0.65, s * 0.95), s * 0.22, s * 0.1, _fill(dark));

  // Arms: the right one waves
  canvas.save();
  canvas.translate(s * 0.13, s * 0.6);
  canvas.rotate(0.5 + sway * 0.08);
  _oval(canvas, Offset(-s * 0.02, s * 0.06), s * 0.12, s * 0.26, _fill(dark));
  canvas.restore();
  canvas.save();
  canvas.translate(s * 0.87, s * 0.52);
  canvas.rotate(0.55 + sway * 0.4);
  _oval(canvas, Offset(0, -s * 0.09), s * 0.12, s * 0.27, _fill(dark));
  canvas.restore();

  _topper(canvas, s, color, dark, style, sway);

  // Body and tummy
  _oval(canvas, Offset(s * 0.5, s * 0.565), s * 0.8, s * 0.79, _fill(color));
  _oval(canvas, Offset(s * 0.36, s * 0.27), s * 0.2, s * 0.08, _fill(Colors.white.withValues(alpha: 0.25)));
  canvas.drawCircle(Offset(s * 0.5, s * 0.67), s * 0.265, _fill(Colors.white));

  // Eyes, shut for a moment twice in every loop
  final isBlinking = (t * 2) % 1 > 0.95;
  for (var side = -1; side <= 1; side += 2) {
    final eye = Offset(s * (0.5 + side * 0.125), s * 0.285);
    if (isLaughing) {
      final lid = Path()
        ..moveTo(eye.dx - s * 0.07, eye.dy + s * 0.03)
        ..quadraticBezierTo(
          eye.dx,
          eye.dy - s * 0.07,
          eye.dx + s * 0.07,
          eye.dy + s * 0.03,
        );
      canvas.drawPath(lid, _stroke(AppColors.navy, s * 0.032));
    } else if (isBlinking) {
      final lid = Path();
      lid.moveTo(eye.dx - s * 0.07, eye.dy);
      lid.quadraticBezierTo(eye.dx, eye.dy + s * 0.06, eye.dx + s * 0.07, eye.dy);
      canvas.drawPath(lid, _stroke(AppColors.navy, s * 0.028));
    } else {
      canvas.drawCircle(eye, s * 0.1, _fill(Colors.white));
      canvas.drawCircle(Offset(eye.dx + look * s * 0.03, eye.dy + s * 0.01), s * 0.058, _fill(AppColors.navy));
      canvas.drawCircle(Offset(eye.dx + look * s * 0.03 + s * 0.02, eye.dy - s * 0.012), s * 0.02, _fill(Colors.white));
    }
    _oval(canvas, Offset(s * (0.5 + side * 0.28), s * 0.385), s * 0.1, s * 0.06, _fill(AppColors.cardPink.withValues(alpha: 0.8)));
  }
  if (isLaughing) {
    final mouth = Rect.fromCenter(
      center: Offset(s * 0.5, s * 0.36),
      width: s * 0.22,
      height: s * 0.17,
    );
    // The flat top makes it a wide grin
    canvas.drawArc(mouth, 0, math.pi, true, _fill(AppColors.navy));
    _oval(
      canvas,
      Offset(s * 0.5, s * 0.42),
      s * 0.1,
      s * 0.04,
      _fill(AppColors.numberCoral),
    );
  }
}
