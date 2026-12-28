import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_routes.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/extensions/responsive_extension.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/utils/kid_voice_lines.dart';
import 'package:zuvio_kids/core/widgets/animated_kid_background.dart';
import 'package:zuvio_kids/core/widgets/kid_back_button.dart';
import 'package:zuvio_kids/core/widgets/kid_fit_grid.dart';
import 'package:zuvio_kids/core/widgets/kid_play_card.dart';
import 'package:zuvio_kids/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/kid_guide_banner.dart';
import 'package:zuvio_kids/features/words/domain/entities/word_topic.dart';
import 'package:zuvio_kids/features/words/presentation/providers/words_provider.dart';
import 'package:zuvio_kids/features/words/presentation/widgets/word_topic_card.dart';

/// The topics of one word world. All of them are open from the start.
/// Layer: Presentation Screen
class WordsHubScreen extends ConsumerWidget {
  const WordsHubScreen({super.key, required this.world});

  final WordWorld world;

  String _title(AppLocalizations l10n, WordTopic topic) => switch (topic) {
        WordTopic.fruits => l10n.wordsFruits,
        WordTopic.vegetables => l10n.wordsVegetables,
        WordTopic.meals => l10n.wordsMeals,
        WordTopic.vehicles => l10n.wordsVehicles,
        WordTopic.body => l10n.wordsBody,
        WordTopic.clothes => l10n.wordsClothes,
      };

  void _open(BuildContext context, WidgetRef ref, WordTopic topic) {
    KidSoundService.instance
      ..stop()
      ..playEffect(KidEffect.pop);
    ref.read(wordLessonNotifierProvider.notifier).start(topic);
    Navigator.pushNamed(context, AppRoutes.wordsLesson);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.themePalette;
    final colors = palette.sessionColors;
    final isFood = world == WordWorld.food;
    final starsByTopic =
        ref.watch(wordProgressNotifierProvider).valueOrNull ?? const {};

    return Scaffold(
      backgroundColor: palette.scaffoldBackground,
      body: AnimatedKidBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            child: Column(
              children: [
                Row(
                  children: [
                    KidBackButton(onTap: () => Navigator.pop(context)),
                    const SizedBox(width: AppSizes.gapM),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          isFood ? l10n.categoryFood : l10n.categoryWorld,
                          style: AppTextStyles.cardTitle.copyWith(fontSize: 28),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.gapM),
                KidGuideBanner(
                  friendAvatar: ref.watch(friendAvatarProvider),
                  text: l10n.wordsHubGuide,
                  voice:
                      isFood ? KidVoiceLines.foodHub : KidVoiceLines.worldHub,
                ),
                const SizedBox(height: AppSizes.gapM),
                Expanded(
                  child: KidFitGrid(
                    columns: context.kidLayout(
                      phone: 1,
                      upright: 1,
                      sideways: 3,
                    ),
                    spacing: AppSizes.gapM,
                    maxAspectHeight: context.kidLayout(
                      phone: 0.6,
                      upright: 0.45,
                      sideways: 1.1,
                    ),
                    minTileHeight: 110,
                    children: [
                      for (final (index, topic) in WordTopic.of(world).indexed)
                        KidPlayCard(
                          index: index,
                          isLocked: false,
                          isCompleted: starsByTopic.containsKey(topic),
                          child: WordTopicCard(
                            title: _title(l10n, topic),
                            pictures: topic.pictures,
                            stars: starsByTopic[topic] ?? 0,
                            color: colors[index % colors.length],
                            onTap: () => _open(context, ref, topic),
                          ),
                        ),
                    ],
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
