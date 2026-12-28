import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/kid_button.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_star_row.dart';

/// Celebrates a finished step and leads on to the next one.
/// Layer: Presentation Widget
class AdventureResultView extends StatelessWidget {
  const AdventureResultView({
    super.key,
    required this.animalId,
    required this.stars,
    required this.onNext,
    required this.onPlayAgain,
  });

  /// The animal that waited at this step.
  final String animalId;
  final int stars;

  /// Null at the end of the path.
  final VoidCallback? onNext;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onNext = this.onNext;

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
                    onNext == null
                        ? l10n.adventureAllDone
                        : l10n.adventureStepDone,
                    style: AppTextStyles.splashTitle,
                  ),
                  const SizedBox(height: AppSizes.gapM),
                  KidIdle(
                    lift: 12,
                    child: SvgPicture.asset(
                      '${CommonKeys.assetsAnimals}$animalId.svg',
                      width: 200,
                      height: 200,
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
                      child: AdventureStarRow(earned: stars, size: 56),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.gapM),
        if (onNext != null) ...[
          KidButton(label: l10n.adventureNextStep, onPressed: onNext),
          const SizedBox(height: AppSizes.gapM),
        ],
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
