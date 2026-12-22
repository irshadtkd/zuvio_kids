import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_motion.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';

/// Makes a friend look like it is talking: whenever the app's voice speaks,
/// [child] bounces along and sound waves come out of it. Otherwise it sways.
/// Layer: Core Widget
class KidTalking extends StatefulWidget {
  const KidTalking({super.key, required this.child});

  final Widget child;

  @override
  State<KidTalking> createState() => _KidTalkingState();
}

class _KidTalkingState extends State<KidTalking>
    with SingleTickerProviderStateMixin {
  static const int _bouncesPerLoop = 8;

  late final AnimationController _controller;
  late final Listenable _changes;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    _changes = Listenable.merge([
      _controller,
      KidSoundService.instance.isSpeaking,
    ]);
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
    final waveColor = context.themePalette.primary;

    return AnimatedBuilder(
      animation: _changes,
      builder: (context, child) {
        final isSpeaking = KidSoundService.instance.isSpeaking.value;
        final angle = _controller.value * 2 * math.pi;
        final bounce =
            isSpeaking ? math.sin(angle * _bouncesPerLoop).abs() : 0.0;

        return CustomPaint(
          foregroundPainter: isSpeaking
              ? _SoundWavesPainter(
                  progress: _controller.value * _bouncesPerLoop % 1,
                  color: waveColor,
                )
              : null,
          child: Transform.rotate(
            angle: math.sin(angle) * 0.05,
            child: Transform.scale(
              alignment: Alignment.bottomCenter,
              scaleX: 1 + bounce * 0.03,
              scaleY: 1 - bounce * 0.07,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Curved waves spreading out from both sides of the friend.
class _SoundWavesPainter extends CustomPainter {
  const _SoundWavesPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final base = size.shortestSide * 0.52;

    for (var i = 0; i < 2; i++) {
      final t = (progress + i / 2) % 1;
      final paint = Paint()
        ..color = color.withValues(alpha: 1 - t)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = size.shortestSide * 0.045;
      final bounds = Rect.fromCircle(
        center: center,
        radius: base + size.shortestSide * 0.16 * t,
      );
      canvas.drawArc(bounds, -0.45, 0.9, false, paint);
      canvas.drawArc(bounds, math.pi - 0.45, 0.9, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SoundWavesPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
