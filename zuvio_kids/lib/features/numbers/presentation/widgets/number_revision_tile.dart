import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';

/// Frog on a lily pad carrying one number on the revision board.
/// - [isFaded]: the number has already been counted
/// - [isNext]: shows the pointing hand on the next number to count
/// Layer: Presentation Widget
class NumberRevisionTile extends StatelessWidget {
  const NumberRevisionTile({
    super.key,
    required this.value,
    required this.size,
    required this.isFaded,
    required this.isNext,
    required this.onTap,
  });

  final int value;
  final double size;
  final bool isFaded;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final padHeight = size * 0.24;
    final tummySize = size * 0.4;

    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: isFaded ? 0.45 : 1,
                child: Stack(
                  children: [
                    // Lily pad
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: padHeight,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.cardBlue,
                          borderRadius: BorderRadius.all(
                            Radius.elliptical(size / 2, padHeight / 2),
                          ),
                        ),
                      ),
                    ),
                    SvgPicture.asset(
                      CommonKeys.assetCountingFrog,
                      width: size,
                      height: size,
                      excludeFromSemantics: true,
                    ),
                    // Number on the frog's tummy
                    Positioned(
                      left: (size - tummySize) / 2,
                      top: size * 0.56,
                      width: tummySize,
                      height: tummySize,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(tummySize * 0.1),
                          child: FittedBox(
                            child: Text(
                              '$value',
                              style: AppTextStyles.cardTitle.copyWith(
                                color: AppColors.numberCoral,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isNext)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: KidIdle(
                    lift: 8,
                    child: Icon(
                      Icons.touch_app_rounded,
                      size: size * 0.34,
                      color: AppColors.accent,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
