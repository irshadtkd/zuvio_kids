import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:zuvio_kids/core/utils/kid_motion.dart';

/// The silly ways a [KidSillyDance] can move.
enum KidDanceMove { wobble, hop, spin, stretch, swell, headstand }

/// Makes its child do one silly dance each time [trigger] changes to a new
/// value. A null [trigger] means standing still.
/// Layer: Core Widget
class KidSillyDance extends StatefulWidget {
  const KidSillyDance({
    super.key,
    required this.trigger,
    required this.move,
    required this.child,
  });

  final int? trigger;
  final KidDanceMove move;
  final Widget child;

  @override
  State<KidSillyDance> createState() => _KidSillyDanceState();
}

class _KidSillyDanceState extends State<KidSillyDance>
    with SingleTickerProviderStateMixin {
  static const double _hopHeight = 14;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
  }

  @override
  void didUpdateWidget(covariant KidSillyDance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger == widget.trigger || widget.trigger == null) return;
    if (!KidMotion.isReduced(context)) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        // Every move starts and ends standing still
        final fade = math.sin(t * math.pi);
        final beat = math.sin(t * 8 * math.pi) * fade;

        final (angle, lift, scaleX, scaleY) = switch (widget.move) {
          KidDanceMove.wobble => (beat * 0.3, 0.0, 1.0, 1.0),
          KidDanceMove.hop => (
              beat * 0.08,
              beat.abs() * _hopHeight,
              1 - beat * 0.1,
              1 + beat * 0.1,
            ),
          KidDanceMove.spin => (
              Curves.easeInOut.transform(t) * 4 * math.pi,
              0.0,
              1.0,
              1.0,
            ),
          KidDanceMove.stretch => (0.0, 0.0, 1 - beat * 0.2, 1 + beat * 0.15),
          KidDanceMove.swell => (
              beat * 0.08,
              0.0,
              1 + fade * 0.15,
              1 + fade * 0.15,
            ),
          KidDanceMove.headstand => (
              Curves.easeInOut.transform(fade) * math.pi,
              0.0,
              1.0,
              1.0,
            ),
        };

        return Transform.translate(
          offset: Offset(0, -lift),
          child: Transform.rotate(
            angle: angle,
            child: Transform.scale(
              scaleX: scaleX,
              scaleY: scaleY,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
