import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/kid_burst_painter.dart';
import 'package:zuvio_kids/core/widgets/kid_shake.dart';

/// Makes a quiz option react when it is answered: a happy hop with a burst of
/// stars when right, a gentle shake when wrong, each with its own sound.
/// Layer: Core Widget
class KidAnswerReaction extends StatefulWidget {
  const KidAnswerReaction({
    super.key,
    required this.result,
    required this.child,
  });

  /// True if this option was picked and is right, false if picked and wrong,
  /// null if it has not been picked.
  final bool? result;
  final Widget child;

  @override
  State<KidAnswerReaction> createState() => _KidAnswerReactionState();
}

class _KidAnswerReactionState extends State<KidAnswerReaction>
    with SingleTickerProviderStateMixin {
  static const double _hopHeight = 16;
  static const double _burstRadius = 90;

  late final AnimationController _hop;
  int _wrongCount = 0;

  @override
  void initState() {
    super.initState();
    _hop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void didUpdateWidget(covariant KidAnswerReaction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result == widget.result) return;
    if (widget.result == true) {
      _hop.forward(from: 0);
      KidSoundService.instance.playEffect(KidEffect.correct);
    }
    if (widget.result == false) {
      _wrongCount++;
      KidSoundService.instance.playEffect(KidEffect.wrong);
    }
  }

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: KidBurstPainter(
        animation: _hop,
        colors: context.themePalette.sessionColors,
        radius: _burstRadius,
      ),
      child: AnimatedBuilder(
        animation: _hop,
        builder: (context, child) {
          final t = _hop.value;
          final height = math.sin(t * math.pi * 2).abs() * (1 - t);
          return Transform.translate(
            offset: Offset(0, -_hopHeight * height),
            child: child,
          );
        },
        child: KidShake(trigger: _wrongCount, child: widget.child),
      ),
    );
  }
}
