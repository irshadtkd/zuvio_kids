import 'package:zuvio_kids/features/listening/domain/entities/listening_question.dart';

/// State of one Listen & Play game.
/// Layer: Presentation
class ListeningState {
  const ListeningState({
    required this.questions,
    this.index = 0,
    this.lastPick,
    this.wrongPicks = const {},
    this.isFinished = false,
    this.newStickerId,
  });

  final List<ListeningQuestion> questions;
  final int index;

  /// The picture tapped most recently in this round.
  final ListeningItem? lastPick;

  /// Every wrong picture tapped in this round.
  final Set<ListeningItem> wrongPicks;
  final bool isFinished;

  /// Animal sticker won by finishing, or null if the album is already full.
  final String? newStickerId;

  ListeningQuestion get question => questions[index];

  bool get isAnswered => lastPick == question.answer;

  /// Moves to round [newIndex] with nothing tapped yet.
  ListeningState goTo(int newIndex) =>
      ListeningState(questions: questions, index: newIndex);

  ListeningState copyWith({
    ListeningItem? lastPick,
    Set<ListeningItem>? wrongPicks,
    bool? isFinished,
    String? newStickerId,
  }) {
    return ListeningState(
      questions: questions,
      index: index,
      lastPick: lastPick ?? this.lastPick,
      wrongPicks: wrongPicks ?? this.wrongPicks,
      isFinished: isFinished ?? this.isFinished,
      newStickerId: newStickerId ?? this.newStickerId,
    );
  }
}
