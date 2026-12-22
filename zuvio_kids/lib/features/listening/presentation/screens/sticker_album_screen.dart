import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/extensions/responsive_extension.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_voice_lines.dart';
import 'package:zuvio_kids/core/widgets/animated_kid_background.dart';
import 'package:zuvio_kids/core/widgets/kid_back_button.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/features/listening/data/datasources/listening_question_data.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_provider.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/sticker_tile.dart';
import 'package:zuvio_kids/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/kid_guide_banner.dart';

/// Album of every animal sticker: won ones in color, the rest as shadows.
/// Layer: Presentation Screen
class StickerAlbumScreen extends ConsumerWidget {
  const StickerAlbumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.themePalette;
    const animalIds = ListeningQuestionData.animalIds;

    return Scaffold(
      backgroundColor: palette.scaffoldBackground,
      body: AnimatedKidBackground(
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.paddingM,
              AppSizes.paddingM,
              AppSizes.paddingM,
              0,
            ),
            child: ref.watch(stickersNotifierProvider).when(
                  loading: () => const SizedBox.shrink(),
                  error: (err, stack) => const SizedBox.shrink(),
                  data: (won) => Column(
                    children: [
                      Row(
                        children: [
                          KidBackButton(onTap: () => Navigator.pop(context)),
                          const Spacer(),
                          _CountPill(won: won.length, total: animalIds.length),
                        ],
                      ),
                      const SizedBox(height: AppSizes.gapM),
                      KidGuideBanner(
                        friendAvatar: ref.watch(friendAvatarProvider),
                        text: l10n.stickersTitle,
                        voice: won.isEmpty
                            ? KidVoiceLines.stickersEmpty
                            : KidVoiceLines.stickersIntro,
                      ),
                      const SizedBox(height: AppSizes.gapM),
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            AppSizes.paddingS,
                            AppSizes.paddingS,
                            AppSizes.paddingS,
                            AppSizes.paddingXL,
                          ),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: context.kidLayout(
                              phone: 3,
                              upright: 4,
                              sideways: 5,
                            ),
                            mainAxisSpacing: AppSizes.gapM,
                            crossAxisSpacing: AppSizes.gapM,
                          ),
                          itemCount: animalIds.length,
                          itemBuilder: (context, index) => KidPopIn(
                            index: index,
                            child: StickerTile(
                              animalId: animalIds[index],
                              isWon: won.contains(animalIds[index]),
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

class _CountPill extends StatelessWidget {
  const _CountPill({required this.won, required this.total});

  final int won;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingL,
        vertical: AppSizes.paddingS,
      ),
      decoration: BoxDecoration(
        color: context.themePalette.highlight,
        borderRadius: BorderRadius.circular(AppSizes.radiusCircle),
      ),
      child: Text(
        '$won / $total',
        style: AppTextStyles.starBadgeText.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: AppColors.navy,
        ),
      ),
    );
  }
}
