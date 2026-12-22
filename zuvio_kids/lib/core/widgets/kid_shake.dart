import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Shakes its child from side to side each time [trigger] changes.
/// Layer: Core Widget
class KidShake extends StatefulWidget {
  const KidShake({super.key, required this.trigger, required this.child});

  final int trigger;
  final Widget child;

  @override
  State<KidShake> createState() => _KidShakeState();
}

class _KidShakeState extends State<KidShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
  }

  @override
  void didUpdateWidget(covariant KidShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) _controller.forward(from: 0);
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
        final dx = math.sin(t * math.pi * 6) * (1 - t) * 8;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: widget.child,
    );
  }
}
