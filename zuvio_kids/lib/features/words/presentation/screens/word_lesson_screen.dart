import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/feedback_voice_bank.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/animated_kid_background.dart';
import 'package:zuvio_kids/core/widgets/kid_back_button.dart';
import 'package:zuvio_kids/core/widgets/kid_confetti_overlay.dart';
import 'package:zuvio_kids/features/words/presentation/providers/word_lesson.dart';
import 'package:zuvio_kids/features/words/presentation/providers/words_provider.dart';
import 'package:zuvio_kids/features/words/presentation/widgets/word_find_view.dart';
import 'package:zuvio_kids/features/words/presentation/widgets/word_meet_view.dart';
import 'package:zuvio_kids/features/words/presentation/widgets/word_result_view.dart';

/// Plays one word lesson: meet the words, find them, win stars.
/// Layer: Presentation Screen
class WordLessonScreen extends ConsumerStatefulWidget {
  const WordLessonScreen({super.key});

  @override
  ConsumerState<WordLessonScreen> createState() => _WordLessonScreenState();
}

class _WordLessonScreenState extends ConsumerState<WordLessonScreen> {
  final _confettiKey = GlobalKey<KidConfettiOverlayState>();

  void _onLessonChanged(WordLesson? previous, WordLesson next) {
    if (next.stage != WordStage.done || previous?.stage == WordStage.done) {
      return;
    }
    _confettiKey.currentState?.burst();
    KidSoundService.instance
      ..playEffect(KidEffect.win)
      ..speak(FeedbackVoiceBank.randomCelebration());
  }

  Widget _buildStage(WordLesson lesson) {
    final notifier = ref.read(wordLessonNotifierProvider.notifier);

    return switch (lesson.stage) {
      WordStage.meet => WordMeetView(
          lesson: lesson,
          onWordTapped: notifier.showWord,
          onNext: notifier.nextWord,
        ),
      WordStage.find => WordFindView(
          key: ValueKey(lesson.attempt),
          onRightAnswer: () => _confettiKey.currentState?.smallBurst(),
        ),
      WordStage.done => WordResultView(
          pictures: lesson.topic.pictures,
          stars: lesson.stars,
          onPickAnother: () => Navigator.pop(context),
          onPlayAgain: () => notifier.start(lesson.topic),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final lesson = ref.watch(wordLessonNotifierProvider);
    ref.listen(wordLessonNotifierProvider, _onLessonChanged);

    return PopScope<Object?>(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) KidSoundService.instance.stop();
      },
      child: Scaffold(
        backgroundColor: context.themePalette.scaffoldBackground,
        body: AnimatedKidBackground(
          child: Stack(
            children: [
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingM),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: KidBackButton(
                          onTap: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(height: AppSizes.gapS),
                      Expanded(child: _buildStage(lesson)),
                    ],
                  ),
                ),
              ),
              KidConfettiOverlay(key: _confettiKey),
            ],
          ),
        ),
      ),
    );
  }
}
