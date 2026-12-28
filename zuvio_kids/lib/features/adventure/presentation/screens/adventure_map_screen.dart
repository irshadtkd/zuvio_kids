import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_routes.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/utils/kid_voice_lines.dart';
import 'package:zuvio_kids/core/widgets/animated_kid_background.dart';
import 'package:zuvio_kids/core/widgets/kid_back_button.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_stop.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_provider.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_star_row.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_trail.dart';
import 'package:zuvio_kids/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/kid_guide_banner.dart';

/// The Adventure Path: small steps that open one after another.
/// Layer: Presentation Screen
class AdventureMapScreen extends ConsumerWidget {
  const AdventureMapScreen({super.key});

  void _onStopTapped(
    BuildContext context,
    WidgetRef ref,
    AdventureStop stop,
    Map<int, int> starsByStop,
  ) {
    final sound = KidSoundService.instance;
    if (!AdventurePath.isOpen(stop, starsByStop)) {
      sound
        ..playEffect(KidEffect.wrong)
        ..speak(KidVoiceLines.cardLocked);
      return;
    }
    sound
      ..stop()
      ..playEffect(KidEffect.pop);
    ref.read(adventureSessionProvider.notifier).start(stop);
    Navigator.pushNamed(context, AppRoutes.adventureGame);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.themePalette.scaffoldBackground,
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
            child: ref.watch(adventureProgressNotifierProvider).when(
                  loading: () => const SizedBox.shrink(),
                  error: (err, stack) => const SizedBox.shrink(),
                  data: (starsByStop) => Column(
                    children: [
                      Row(
                        children: [
                          KidBackButton(onTap: () => Navigator.pop(context)),
                          const Spacer(),
                          _StarsPill(starsByStop: starsByStop),
                        ],
                      ),
                      const SizedBox(height: AppSizes.gapM),
                      KidGuideBanner(
                        friendAvatar: ref.watch(friendAvatarProvider),
                        text: l10n.adventureMapGuide,
                        voice: KidVoiceLines.adventureMap,
                      ),
                      const SizedBox(height: AppSizes.gapS),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppSizes.maxButtonWidth,
                            ),
                            child: AdventureTrail(
                              starsByStop: starsByStop,
                              onStopTapped: (stop) => _onStopTapped(
                                context,
                                ref,
                                stop,
                                starsByStop,
                              ),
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

/// Stars won so far, out of all the stars on the path.
class _StarsPill extends StatelessWidget {
  const _StarsPill({required this.starsByStop});

  final Map<int, int> starsByStop;

  @override
  Widget build(BuildContext context) {
    final won = starsByStop.values.fold(0, (sum, stars) => sum + stars);
    final total = AdventurePath.stops.length * AdventureStarRow.total;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingM,
        vertical: AppSizes.paddingS,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusCircle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: AppColors.starYellow),
          const SizedBox(width: AppSizes.gapXS),
          Text('$won / $total', style: AppTextStyles.starBadgeText),
        ],
      ),
    );
  }
}
