import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/providers/star_points_provider.dart';
import 'package:zuvio_kids/features/listening/data/datasources/listening_question_data.dart';
import 'package:zuvio_kids/features/listening/domain/entities/listening_question.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_provider.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_state.dart';
import 'package:zuvio_kids/features/onboarding/presentation/providers/onboarding_provider.dart';

/// Runs the Listen & Play game.
/// Layer: Presentation
class ListeningNotifier extends Notifier<ListeningState> {
  /// Stars given for finishing a game.
  static const int starsPerGame = 5;

  @override
  ListeningState build() => _createGame();

  ListeningState _createGame() {
    final studentClass =
        ref.read(onboardingNotifierProvider).valueOrNull?.studentClass ??
            CommonKeys.defaultClass;
    return ListeningState(
      questions: ListeningQuestionData().createGame(studentClass),
    );
  }

  /// Starts a new game with fresh questions.
  void start() => state = _createGame();

  /// Records a tap on [item]. Returns true if it is right, false if it is
  /// wrong, or null if this round has already been answered.
  bool? pick(ListeningItem item) {
    if (state.isAnswered || state.isFinished) return null;

    final isRight = item == state.question.answer;
    state = state.copyWith(
      lastPick: item,
      wrongPicks: isRight ? null : {...state.wrongPicks, item},
    );
    return isRight;
  }

  /// Moves to the next round, or finishes the game and gives the rewards.
  Future<void> next() async {
    if (state.isFinished) return;
    if (state.index < state.questions.length - 1) {
      state = state.goTo(state.index + 1);
      return;
    }

    final lastRound = state;
    await ref.read(starPointsNotifierProvider.notifier).awardPoints(starsPerGame);
    final sticker = await ref.read(stickersNotifierProvider.notifier).awardNext();
    // Don't touch a new game that was started while the rewards were saved
    if (!identical(state, lastRound)) return;
    state = lastRound.copyWith(isFinished: true, newStickerId: sticker);
  }
}
