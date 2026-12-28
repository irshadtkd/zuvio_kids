import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/kid_button.dart';
import 'package:zuvio_kids/core/widgets/kid_nudge.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/core/widgets/kid_progress_trail.dart';
import 'package:zuvio_kids/features/words/presentation/providers/word_lesson.dart';
import 'package:zuvio_kids/features/words/presentation/widgets/word_card.dart';

/// First step of a lesson: meet the words one by one.
/// Layer: Presentation Widget
class WordMeetView extends StatelessWidget {
  const WordMeetView({
    super.key,
    required this.lesson,
    required this.onWordTapped,
    required this.onNext,
  });

  final WordLesson lesson;

  /// Called with the position of a word tapped in the trail.
  final ValueChanged<int> onWordTapped;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final word = lesson.word;

    return KidNudge(
      onIdle: () => KidSoundService.instance.speak(word.line),
      child: Column(
        children: [
          KidProgressTrail(
            total: lesson.words.length,
            currentIndex: lesson.wordIndex,
            onTapped: onWordTapped,
          ),
          const SizedBox(height: AppSizes.gapM),
          Expanded(
            child: KidPopIn(
              // A fresh card for every word, so each one introduces itself
              key: ValueKey((lesson.attempt, lesson.wordIndex)),
              child: WordCard(word: word, moveIndex: lesson.wordIndex),
            ),
          ),
          const SizedBox(height: AppSizes.gapL),
          KidButton(
            label: lesson.isLastWord ? l10n.wordsPlay : l10n.btnNext,
            onPressed: onNext,
          ),
          const SizedBox(height: AppSizes.gapS),
        ],
      ),
    );
  }
}
