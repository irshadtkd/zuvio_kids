import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_motion.dart';
import 'package:zuvio_kids/core/widgets/kid_burst_painter.dart';

/// Pops a burst of stars wherever the child touches the screen.
/// Wraps the whole app and never blocks touches.
/// Layer: Core Widget
class KidTouchSparkles extends StatefulWidget {
  const KidTouchSparkles({super.key, required this.child});

  final Widget child;

  @override
  State<KidTouchSparkles> createState() => _KidTouchSparklesState();
}

class _KidTouchSparklesState extends State<KidTouchSparkles>
    with TickerProviderStateMixin {
  static const int _maxBursts = 5;
  static const double _burstRadius = 46;

  final Map<AnimationController, Offset> _bursts = {};

  void _addBurst(PointerDownEvent event) {
    if (KidMotion.isReduced(context) || _bursts.length >= _maxBursts) return;

    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    setState(() => _bursts[controller] = event.localPosition);
    controller
      ..addStatusListener((status) {
        if (status != AnimationStatus.completed || !mounted) return;
        setState(() => _bursts.remove(controller));
        controller.dispose();
      })
      ..forward();
  }

  @override
  void dispose() {
    for (final controller in _bursts.keys) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themePalette.sessionColors;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _addBurst,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          for (final burst in _bursts.entries)
            IgnorePointer(
              key: ObjectKey(burst.key),
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: KidBurstPainter(
                    animation: burst.key,
                    colors: colors,
                    radius: _burstRadius,
                    center: burst.value,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
