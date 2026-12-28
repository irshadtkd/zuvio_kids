import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/utils/feedback_voice_bank.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/utils/kid_voice_lines.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_nudge.dart';
import 'package:zuvio_kids/core/widgets/kid_progress_trail.dart';
import 'package:zuvio_kids/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/kid_friend_bubble.dart';
import 'package:zuvio_kids/features/words/presentation/providers/words_provider.dart';
import 'package:zuvio_kids/features/words/presentation/widgets/word_options_board.dart';

/// Second step of a lesson: find the word that is said. Rounds move on by
/// themselves, so there is nothing to read.
/// Layer: Presentation Widget
class WordFindView extends ConsumerStatefulWidget {
  const WordFindView({super.key, required this.onRightAnswer});

  final VoidCallback onRightAnswer;

  @override
  ConsumerState<WordFindView> createState() => _WordFindViewState();
}

class _WordFindViewState extends ConsumerState<WordFindView> {
  /// Shortest time a celebration stays on screen, even with the sound off.
  static const Duration _celebration = Duration(milliseconds: 1600);

  /// Moves the game along if the device never reports that it stopped talking.
  static const Duration _longestSpeech = Duration(seconds: 9);

  Timer? _celebrationTimer;

  @override
  void initState() {
    super.initState();
    _askAfterFrame();
  }

  @override
  void dispose() {
    _celebrationTimer?.cancel();
    super.dispose();
  }

  void _askAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _ask();
    });
  }

  /// Says the current question. Also used to repeat it.
  void _ask() {
    final lesson = ref.read(wordLessonNotifierProvider);
    if (lesson.isAnswered) return;
    KidSoundService.instance
        .speak(KidVoiceLines.findWord(lesson.question.answer.name));
  }

  void _onPicked(int option) {
    final question = ref.read(wordLessonNotifierProvider).question;
    final isRight = ref.read(wordLessonNotifierProvider.notifier).pick(option);
    if (isRight == null) return;

    final answer = question.answer.name;
    if (isRight) {
      widget.onRightAnswer();
      _celebrateAndMoveOn(
        KidVoiceLines.foundWord(FeedbackVoiceBank.randomCheer(), answer),
      );
    } else {
      KidSoundService.instance.speak(
        KidVoiceLines.otherWord(question.options[option].name, answer),
      );
    }
  }

  Future<void> _celebrateAndMoveOn(String line) async {
    final celebrated = Completer<void>();
    _celebrationTimer?.cancel();
    _celebrationTimer = Timer(_celebration, celebrated.complete);
    await Future.wait<void>([
      KidSoundService.instance
          .speak(line)
          .timeout(_longestSpeech, onTimeout: () {}),
      celebrated.future,
    ]);
    // Also stops here while the screen slides away
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;

    final isLastRound = ref.read(wordLessonNotifierProvider).isLastRound;
    ref.read(wordLessonNotifierProvider.notifier).nextRound();
    if (!isLastRound) _askAfterFrame();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lesson = ref.watch(wordLessonNotifierProvider);

    return KidNudge(
      key: ValueKey(lesson.round),
      enabled: !lesson.isAnswered,
      onIdle: _ask,
      child: Column(
        children: [
          KidProgressTrail(
            total: lesson.questions.length,
            currentIndex: lesson.round,
          ),
          const SizedBox(height: AppSizes.gapM),
          KidBounce(
            child: GestureDetector(
              onTap: _ask,
              child: KidFriendBubble(
                friendAvatar: ref.watch(friendAvatarProvider),
                text: l10n.wordsFind(lesson.question.answer.label),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.gapM),
          Expanded(
            child: WordOptionsBoard(lesson: lesson, onPicked: _onPicked),
          ),
        ],
      ),
    );
  }
}
