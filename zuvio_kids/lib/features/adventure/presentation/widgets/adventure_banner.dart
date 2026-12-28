import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_stop.dart';

/// Wide button on Home that opens the Adventure Path. Shows the animal that
/// waits at the next step and how far the child has come.
/// Layer: Presentation Widget
class AdventureBanner extends StatelessWidget {
  const AdventureBanner({
    super.key,
    required this.starsByStop,
    required this.onTap,
  });

  static const double _height = 84;
  static const double _animalSize = 58;

  final Map<int, int> starsByStop;
  final VoidCallback onTap;

  void _onTap() {
    KidSoundService.instance.playEffect(KidEffect.pop);
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.themePalette;
    final next = AdventurePath.nextStop(starsByStop);
    final total = AdventurePath.stops.length;
    final isAllDone = starsByStop.length >= total;

    return Semantics(
      button: true,
      child: KidBounce(
        child: GestureDetector(
          onTap: _onTap,
          child: Container(
            height: _height,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.lerp(palette.highlight, AppColors.surface, 0.3)!,
                  palette.highlight,
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppColors.surface.withValues(alpha: 0.6),
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.highlightShadow,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                KidIdle(
                  turn: 0.1,
                  child: SvgPicture.asset(
                    '${CommonKeys.assetsAnimals}${next.animalId}.svg',
                    width: _animalSize,
                    height: _animalSize,
                  ),
                ),
                const SizedBox(width: AppSizes.gapM),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.adventureTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.buttonLabel.copyWith(
                          fontSize: 20,
                          height: 1.2,
                        ),
                      ),
                      Text(
                        isAllDone
                            ? l10n.adventureAllDone
                            : l10n.adventureStep(next.number, total),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.homePlaySubtitle.copyWith(
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: AppSizes.gapXS),
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusCircle),
                        child: LinearProgressIndicator(
                          value: (starsByStop.length / total).clamp(0.0, 1.0),
                          minHeight: 8,
                          color: AppColors.kidGreen,
                          backgroundColor:
                              AppColors.surface.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.gapM),
                KidIdle(
                  lift: 0,
                  turn: 0,
                  grow: 0.08,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: AppColors.kidGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: AppColors.surface,
                      size: 38,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
