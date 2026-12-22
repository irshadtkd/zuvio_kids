import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_routes.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/kid_button.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/sticker_tile.dart';

/// Celebrates a finished game with stars and a new animal sticker.
/// Layer: Presentation Widget
class ListeningResultView extends StatelessWidget {
  const ListeningResultView({
    super.key,
    required this.stickerId,
    required this.onPlayAgain,
  });

  /// Animal on the new sticker, or null if the album is already full.
  final String? stickerId;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stickerId = this.stickerId;

    return Column(
      children: [
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (stickerId != null) ...[
                    Text(
                      l10n.listeningNewSticker,
                      style: AppTextStyles.headerTitle.copyWith(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: AppSizes.gapL),
                    KidPopIn(
                      index: 3,
                      child: KidIdle(
                        child: SizedBox.square(
                          dimension: 200,
                          child: StickerTile(
                            animalId: stickerId,
                            isWon: true,
                          ),
                        ),
                      ),
                    ),
                  ] else
                    const KidIdle(
                      child: Text('🏆', style: TextStyle(fontSize: 130)),
                    ),
                  const SizedBox(height: AppSizes.gapL),
                  KidPopIn(
                    index: 6,
                    child: _StarsPill(text: l10n.listeningStarsEarned),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.gapM),
        KidButton(label: l10n.btnPlayAgain, onPressed: onPlayAgain),
        const SizedBox(height: AppSizes.gapM),
        KidButton(
          label: l10n.stickersTitle,
          showArrow: false,
          backgroundColor: context.themePalette.highlight,
          onPressed: () => Navigator.pushNamed(context, AppRoutes.stickers),
        ),
        const SizedBox(height: AppSizes.gapS),
      ],
    );
  }
}

class _StarsPill extends StatelessWidget {
  const _StarsPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingL,
        vertical: AppSizes.paddingS,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusCircle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            color: AppColors.starYellow,
            size: AppSizes.iconL,
          ),
          const SizedBox(width: AppSizes.gapS),
          Text(
            text,
            style: AppTextStyles.speechBubbleBody.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}
