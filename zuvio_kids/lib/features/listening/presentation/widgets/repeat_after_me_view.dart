import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/features/listening/domain/entities/listening_question.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/listening_item_visual.dart';

/// Shows [item] while the friend says its name, then gives the child time to
/// say it too, with a ring that fills up. Nothing is recorded.
/// Layer: Presentation Widget
class RepeatAfterMeView extends StatelessWidget {
  const RepeatAfterMeView({
    super.key,
    required this.item,
    required this.isChildsTurn,
    required this.turnLength,
  });

  final ListeningItem item;
  final bool isChildsTurn;

  /// How long the child has to say the word.
  final Duration turnLength;

  @override
  Widget build(BuildContext context) {
    final palette = context.themePalette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(300.0, constraints.biggest.shortestSide);

        return Center(
          child: KidPopIn(
            child: SizedBox.square(
              dimension: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: size * 0.92,
                    height: size * 0.92,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: KidIdle(
                      child: ListeningItemVisual(item: item, size: size * 0.8),
                    ),
                  ),
                  if (isChildsTurn)
                    Positioned.fill(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: turnLength,
                        builder: (context, value, _) =>
                            CircularProgressIndicator(
                          value: value,
                          strokeWidth: size * 0.05,
                          strokeCap: StrokeCap.round,
                          color: AppColors.kidGreen,
                          backgroundColor: AppColors.surface,
                        ),
                      ),
                    ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: KidIdle(
                      enabled: isChildsTurn,
                      grow: 0.15,
                      child: Container(
                        width: size * 0.28,
                        height: size * 0.28,
                        decoration: BoxDecoration(
                          color: isChildsTurn
                              ? AppColors.kidGreen
                              : palette.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.surface,
                            width: 4,
                          ),
                        ),
                        child: Icon(
                          isChildsTurn
                              ? Icons.record_voice_over_rounded
                              : Icons.hearing_rounded,
                          color: AppColors.surface,
                          size: size * 0.15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
