import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/providers/star_points_provider.dart';
import 'package:zuvio_kids/features/words/data/datasources/word_data.dart';
import 'package:zuvio_kids/features/words/domain/entities/word_topic.dart';
import 'package:zuvio_kids/features/words/presentation/providers/word_lesson.dart';
import 'package:zuvio_kids/features/words/presentation/providers/words_provider.dart';

/// Leads a child through a word lesson and gives its rewards.
/// Layer: Presentation
class WordLessonNotifier extends Notifier<WordLesson> {
  /// Star points given for finishing a lesson.
  static const int pointsPerLesson = 5;

  @override
  WordLesson build() => _create(WordTopic.values.first, 0);

  void start(WordTopic topic) => state = _create(topic, state.attempt + 1);

  WordLesson _create(WordTopic topic, int attempt) => WordLesson(
        topic: topic,
        attempt: attempt,
        words: WordData.wordsOf(topic),
        questions: WordData().createQuestions(topic),
      );

  /// Shows the word at [index].
  void showWord(int index) => state = state.copyWith(wordIndex: index);

  /// Shows the next word, or starts the finding game after the last one.
  void nextWord() {
    if (state.stage != WordStage.meet) return;
    state = state.isLastWord
        ? state.copyWith(stage: WordStage.find)
        : state.copyWith(wordIndex: state.wordIndex + 1);
  }

  /// Records a tap. Returns true if it is right, false if it is wrong, or
  /// null if it does not count.
  bool? pick(int option) {
    if (state.isAnswered || state.wrongPicks.contains(option)) return null;

    final isRight = option == state.question.answerIndex;
    state = isRight
        ? state.copyWith(isAnswered: true)
        : state.copyWith(
            wrongPicks: {...state.wrongPicks, option},
            mistakes: state.mistakes + 1,
          );
    return isRight;
  }

  /// Asks the next question, or ends the lesson after the last one.
  Future<void> nextRound() async {
    if (!state.isAnswered || state.stage != WordStage.find) return;
    if (!state.isLastRound) {
      state = state.copyWith(
        round: state.round + 1,
        isAnswered: false,
        wrongPicks: const {},
      );
      return;
    }

    state = state.copyWith(stage: WordStage.done);
    await ref
        .read(wordProgressNotifierProvider.notifier)
        .record(state.topic, state.stars);
    // Points still loading would be counted as zero
    await ref.read(starPointsNotifierProvider.future);
    await ref
        .read(starPointsNotifierProvider.notifier)
        .awardPoints(pointsPerLesson);
  }
}
