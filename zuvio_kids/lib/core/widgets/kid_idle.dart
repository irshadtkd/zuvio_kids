import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:zuvio_kids/core/utils/kid_motion.dart';

/// Keeps its child gently alive with an endless bob, sway and breathe.
/// Layer: Core Widget
class KidIdle extends StatefulWidget {
  const KidIdle({
    super.key,
    required this.child,
    this.enabled = true,
    this.lift = 5,
    this.turn = 0.04,
    this.grow = 0.03,
  });

  final Widget child;
  final bool enabled;

  /// How far the child rises, in logical pixels.
  final double lift;

  /// How far the child sways each way, in radians.
  final double turn;

  /// How much the child grows, as a fraction of its size.
  final double grow;

  @override
  State<KidIdle> createState() => _KidIdleState();
}

class _KidIdleState extends State<KidIdle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant KidIdle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) _sync();
  }

  void _sync() {
    if (widget.enabled && KidMotion.canLoop(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.reset();
    }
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
        final angle = _controller.value * 2 * math.pi;
        final rise = (1 - math.cos(angle)) / 2;
        return Transform.translate(
          offset: Offset(0, -widget.lift * rise),
          child: Transform.rotate(
            angle: widget.turn * math.sin(angle),
            child: Transform.scale(
              scale: 1 + widget.grow * rise,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
