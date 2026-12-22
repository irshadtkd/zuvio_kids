import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';

/// A trail of dots that turn into stars as the child moves through a lesson.
/// Shrinks to fit narrow screens.
/// Layer: Core Widget
class KidProgressTrail extends StatelessWidget {
  const KidProgressTrail({
    super.key,
    required this.total,
    required this.currentIndex,
    this.activeColor,
    this.onTapped,
  });

  final int total;
  final int currentIndex;

  /// Defaults to the theme's button colour.
  final Color? activeColor;

  /// Called with the position of a tapped dot, if dots can be tapped.
  final ValueChanged<int>? onTapped;

  @override
  Widget build(BuildContext context) {
    final color = activeColor ?? context.themePalette.actionButton;
    final onTapped = this.onTapped;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(total, (index) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTapped == null ? null : () => onTapped(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
              child: KidIdle(
                enabled: index == currentIndex,
                lift: 0,
                turn: 0.12,
                grow: 0.1,
                child: _TrailDot(
                  color: color,
                  isReached: index <= currentIndex,
                  isCurrent: index == currentIndex,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _TrailDot extends StatelessWidget {
  const _TrailDot({
    required this.color,
    required this.isReached,
    required this.isCurrent,
  });

  final Color color;
  final bool isReached;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final size = isCurrent ? 32.0 : 22.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isReached ? color : AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surface, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: AnimatedScale(
        scale: isReached ? 1 : 0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutBack,
        child: FittedBox(
          child: Icon(
            Icons.star_rounded,
            color: isCurrent ? AppColors.surface : AppColors.candyYellow,
          ),
        ),
      ),
    );
  }
}
