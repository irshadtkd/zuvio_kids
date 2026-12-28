import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_stop.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_star_row.dart';

/// One step on the path: an animal on a round stone. The next step to play
/// wiggles, and steps that are not open yet are faded with a lock.
/// Layer: Presentation Widget
class AdventureStopButton extends StatelessWidget {
  const AdventureStopButton({
    super.key,
    required this.stop,
    required this.stars,
    required this.isOpen,
    required this.isNext,
    required this.onTap,
  });

  static const double size = 104;
  static const double _badgeSize = 34;
  static const double _starSize = 24;

  final AdventureStop stop;

  /// Stars won here, or 0 if it has not been finished.
  final int stars;
  final bool isOpen;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.themePalette;
    final chapterColors = palette.sessionColors;
    final color = isOpen
        ? chapterColors[(stop.chapter - 1) % chapterColors.length]
        : AppColors.cardLocked;
    final edge = isNext
        ? palette.actionButton
        : Color.lerp(color, AppColors.navy, 0.28)!;

    return Semantics(
      button: true,
      label: '${stop.number}',
      child: KidIdle(
        enabled: isNext,
        turn: 0.06,
        grow: 0.06,
        child: KidBounce(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(
              width: size,
              height: size + _starSize,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: size,
                    height: size,
                    padding: const EdgeInsets.all(AppSizes.paddingM),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isNext ? edge : AppColors.surface,
                        width: 5,
                      ),
                      boxShadow: [
                        BoxShadow(color: edge, offset: const Offset(0, 6)),
                      ],
                    ),
                    child: Opacity(
                      opacity: isOpen ? 1 : 0.3,
                      child: SvgPicture.asset(
                        '${CommonKeys.assetsAnimals}${stop.animalId}.svg',
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    child: _Badge(
                      size: _badgeSize,
                      child: isOpen
                          ? Text(
                              '${stop.number}',
                              style: AppTextStyles.starBadgeText,
                            )
                          : const Icon(
                              Icons.lock_rounded,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                    ),
                  ),
                  if (stars > 0)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusCircle),
                          ),
                          child: AdventureStarRow(
                            earned: stars,
                            size: _starSize,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: child),
    );
  }
}
