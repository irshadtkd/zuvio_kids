import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';

/// Giggling face in the corner of a Home card. Tapping it makes the card's
/// monster do something silly.
/// Layer: Presentation Widget
class SillyButton extends StatelessWidget {
  const SillyButton({super.key, required this.isActive, required this.onTap});

  /// Easy to hit for small fingers, though the face itself is smaller.
  static const double _touchSize = 52;
  static const double _faceSize = 40;

  /// True while the monster is being silly.
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.themePalette;

    return Semantics(
      button: true,
      label: AppLocalizations.of(context)?.sillyMonsterButton,
      child: KidBounce(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox.square(
            dimension: _touchSize,
            child: Center(
              child: KidIdle(
                enabled: !isActive,
                lift: 0,
                turn: 0.2,
                grow: 0.08,
                child: Container(
                  width: _faceSize,
                  height: _faceSize,
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.candyYellow : AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.primary, width: 2.5),
                  ),
                  child: Icon(
                    Icons.sentiment_very_satisfied_rounded,
                    color: palette.primary,
                    size: 30,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
