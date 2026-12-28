import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/kid_button.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/core/widgets/kid_star_row.dart';

/// Celebrates a finished word lesson.
/// Layer: Presentation Widget
class WordResultView extends StatelessWidget {
  const WordResultView({
    super.key,
    required this.pictures,
    required this.stars,
    required this.onPickAnother,
    required this.onPlayAgain,
  });

  final String pictures;
  final int stars;
  final VoidCallback onPickAnother;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.adventureStepDone,
                    style: AppTextStyles.splashTitle,
                  ),
                  const SizedBox(height: AppSizes.gapM),
                  KidIdle(
                    lift: 12,
                    child: ExcludeSemantics(
                      child: Text(
                        pictures,
                        style: AppTextStyles.base.copyWith(fontSize: 88),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.gapM),
                  KidPopIn(
                    index: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingL,
                        vertical: AppSizes.paddingS,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusCircle),
                      ),
                      child: KidStarRow(earned: stars, size: 56),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.gapM),
        KidButton(label: l10n.wordsPickAnother, onPressed: onPickAnother),
        const SizedBox(height: AppSizes.gapM),
        KidButton(
          label: l10n.btnPlayAgain,
          showArrow: false,
          backgroundColor: context.themePalette.highlight,
          onPressed: onPlayAgain,
        ),
        const SizedBox(height: AppSizes.gapS),
      ],
    );
  }
}
