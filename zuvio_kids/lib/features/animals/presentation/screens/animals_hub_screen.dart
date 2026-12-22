import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_routes.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/errors/error_handler.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/utils/kid_voice_lines.dart';
import 'package:zuvio_kids/core/widgets/animated_kid_background.dart';
import 'package:zuvio_kids/core/widgets/kid_back_button.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_play_card.dart';
import 'package:zuvio_kids/features/home/presentation/widgets/star_badge.dart';
import 'package:zuvio_kids/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/kid_guide_banner.dart';
import '../providers/animals_provider.dart';
import '../widgets/animal_session_card.dart';

/// Hub screen displaying the 2 Animal Learning Sessions.
/// Layer: Presentation Screen
class AnimalsHubScreen extends ConsumerWidget {
  const AnimalsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final asyncState = ref.watch(animalsNotifierProvider);

    return Scaffold(
      body: AnimatedKidBackground(
        child: SafeArea(
        child: asyncState.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.navy),
          ),
          error: (error, _) => Center(
            child: Text(
              ErrorHandler.getLocalizedMessage(error, context),
              style: AppTextStyles.base.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
          ),
          data: (state) {
            final sessions = state.sessions;
            final totalStars = state.totalStars;

            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingL,
                vertical: AppSizes.paddingM,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Top Bar: Back Button + Title + Star Badge ───────────────
                  Row(
                    children: [
                      KidBackButton(onTap: () => Navigator.pop(context)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          l10n.titleAnimals,
                          style: AppTextStyles.headerTitle.copyWith(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                      StarBadge(stars: totalStars),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Subtitle ───────────────────────────────────────────────
                  KidGuideBanner(
                    friendAvatar: ref.watch(friendAvatarProvider),
                    text: l10n.animalsHubSubtitle,
                    voice: KidVoiceLines.animalsHub,
                  ),
                  const SizedBox(height: 20),

                  // ── 2 Sessions List ─────────────────────────────────────────
                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: sessions.length,
                      itemBuilder: (context, index) {
                        final session = sessions[index];
                        return KidPlayCard(
                        index: index,
                        isLocked: session.isLocked,
                        isCompleted: session.isCompleted,
                        child: AnimalSessionCard(
                            session: session,
                            onTap: () {
                              ref
                                  .read(animalsNotifierProvider.notifier)
                                  .selectSession(session.id);
                              Navigator.pushNamed(
                                context,
                                AppRoutes.animalsLearning,
                              );
                            },
                          ),
                      );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Sound Quiz Mini-Game Banner ────────────────────────────
                  KidBounce(
                    child: GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.animalsQuiz),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.accent, AppColors.starYellow],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Text('🔊', style: TextStyle(fontSize: 24)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.animalsQuizTitle,
                                    style: AppTextStyles.base.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.animalsQuizHint,
                                    style: AppTextStyles.base.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navy.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.play_circle_fill_rounded,
                              color: AppColors.navy,
                              size: 32,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      ),
    );
  }
}
