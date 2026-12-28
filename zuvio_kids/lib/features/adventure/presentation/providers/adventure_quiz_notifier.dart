import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/features/adventure/data/datasources/adventure_question_data.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_question.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_provider.dart';

/// State of one picture quiz on the path.
/// Layer: Presentation
class AdventureQuizState {
  const AdventureQuizState({
    required this.questions,
    this.index = 0,
    this.isAnswered = false,
    this.wrongPicks = const {},
    this.mistakes = 0,
  });

  final List<AdventureQuestion> questions;
  final int index;
  final bool isAnswered;

  /// Positions of the wrong pictures tapped in this round.
  final Set<int> wrongPicks;

  /// Wrong taps in the whole game.
  final int mistakes;

  AdventureQuestion get question => questions[index];

  bool get isLastRound => index == questions.length - 1;

  /// Everyone who finishes wins at least one star.
  int get stars => switch (mistakes) { <= 1 => 3, <= 3 => 2, _ => 1 };

  /// True for the right pick, false for a wrong one, null if not picked.
  bool? resultOf(int option) {
    if (wrongPicks.contains(option)) return false;
    return isAnswered && option == question.answerIndex ? true : null;
  }
}

/// Runs every game on the path except the matching pairs.
/// Layer: Presentation
class AdventureQuizNotifier extends AutoDisposeNotifier<AdventureQuizState> {
  @override
  AdventureQuizState build() {
    // Not the whole session, or winning stars would start a new game
    ref.watch(adventureSessionProvider.select((session) => session.attempt));
    final stop = ref.read(adventureSessionProvider).stop;
    return AdventureQuizState(
      questions: AdventureQuestionData().createRounds(stop),
    );
  }

  /// Records a tap. Returns true if it is right, false if it is wrong, or
  /// null if it does not count.
  bool? pick(int option) {
    if (state.isAnswered || state.wrongPicks.contains(option)) return null;

    final isRight = option == state.question.answerIndex;
    state = AdventureQuizState(
      questions: state.questions,
      index: state.index,
      isAnswered: isRight,
      wrongPicks: isRight ? state.wrongPicks : {...state.wrongPicks, option},
      mistakes: isRight ? state.mistakes : state.mistakes + 1,
    );
    return isRight;
  }

  void nextRound() {
    if (!state.isAnswered || state.isLastRound) return;
    state = AdventureQuizState(
      questions: state.questions,
      index: state.index + 1,
      mistakes: state.mistakes,
    );
  }
}
