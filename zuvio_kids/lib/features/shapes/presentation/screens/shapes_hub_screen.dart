import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_routes.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/errors/error_handler.dart';
import 'package:zuvio_kids/core/extensions/responsive_extension.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/utils/kid_voice_lines.dart';
import 'package:zuvio_kids/core/widgets/animated_kid_background.dart';
import 'package:zuvio_kids/core/widgets/kid_back_button.dart';
import 'package:zuvio_kids/core/widgets/kid_play_card.dart';
import 'package:zuvio_kids/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/kid_guide_banner.dart';
import 'package:zuvio_kids/features/shapes/presentation/providers/shapes_provider.dart';
import 'package:zuvio_kids/features/shapes/presentation/widgets/shape_session_card.dart';

/// Hub screen displaying all 4 Shapes sessions in a 2-column grid.
/// Layer: Presentation Screen
class ShapesHubScreen extends ConsumerWidget {
  const ShapesHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final asyncState = ref.watch(shapesNotifierProvider);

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
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header: Back Button + Title
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppSizes.paddingL,
                    right: AppSizes.paddingL,
                    top: AppSizes.paddingM,
                    bottom: AppSizes.paddingS,
                  ),
                  child: Row(
                    children: [
                      KidBackButton(onTap: () => Navigator.pop(context)),
                      const SizedBox(width: 16),
                      Text(
                        l10n.shapesHubTitle,
                        style: AppTextStyles.splashTitle.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                ),

                // Subtitle
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingL,
                    vertical: AppSizes.paddingS,
                  ),
                  child: KidGuideBanner(
                    friendAvatar: ref.watch(friendAvatarProvider),
                    text: l10n.shapesHubSubtitle,
                    voice: KidVoiceLines.shapesHub,
                  ),
                ),

                const SizedBox(height: 10),

                // 2-Column Grid of 4 Session Cards
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingL,
                      vertical: AppSizes.paddingS,
                    ),
                    physics: const BouncingScrollPhysics(),
                    gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: context.kidLayout(
                        phone: 1.15,
                        upright: 1.15,
                        sideways: 1.9,
                      ),
                    ),
                    itemCount: state.sessions.length,
                    itemBuilder: (context, index) {
                      final session = state.sessions[index];
                      return KidPlayCard(
                        index: index,
                        isLocked: session.isLocked,
                        isCompleted: session.isCompleted,
                        child: ShapeSessionCard(
                          session: session,
                          onTap: () {
                            ref
                                .read(shapesNotifierProvider.notifier)
                                .selectSession(session.id);
                            Navigator.pushNamed(
                              context,
                              AppRoutes.shapesLearning,
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
      ),
    );
  }
}
