import 'package:zuvio_kids/features/words/domain/entities/word_item.dart';
import 'package:zuvio_kids/features/words/domain/entities/word_topic.dart';

/// The steps of a lesson: first meet the words, then find them.
enum WordStage { meet, find, done }

/// State of one word lesson.
/// Layer: Presentation
class WordLesson {
  const WordLesson({
    required this.topic,
    required this.attempt,
    required this.words,
    required this.questions,
    this.stage = WordStage.meet,
    this.wordIndex = 0,
    this.round = 0,
    this.isAnswered = false,
    this.wrongPicks = const {},
    this.mistakes = 0,
  });

  final WordTopic topic;

  /// Goes up every time a lesson starts, so playing again gives a fresh one.
  final int attempt;
  final List<WordItem> words;
  final List<WordQuestion> questions;
  final WordStage stage;

  /// The word being met.
  final int wordIndex;

  /// The question being asked.
  final int round;
  final bool isAnswered;

  /// Positions of the wrong pictures tapped in this round.
  final Set<int> wrongPicks;

  /// Wrong taps in the whole lesson.
  final int mistakes;

  WordItem get word => words[wordIndex];
  bool get isLastWord => wordIndex == words.length - 1;

  WordQuestion get question => questions[round];
  bool get isLastRound => round == questions.length - 1;

  /// Everyone who finishes wins at least one star.
  int get stars => switch (mistakes) { <= 1 => 3, <= 3 => 2, _ => 1 };

  /// True for the right pick, false for a wrong one, null if not picked.
  bool? resultOf(int option) {
    if (wrongPicks.contains(option)) return false;
    return isAnswered && option == question.answerIndex ? true : null;
  }

  WordLesson copyWith({
    WordStage? stage,
    int? wordIndex,
    int? round,
    bool? isAnswered,
    Set<int>? wrongPicks,
    int? mistakes,
  }) {
    return WordLesson(
      topic: topic,
      attempt: attempt,
      words: words,
      questions: questions,
      stage: stage ?? this.stage,
      wordIndex: wordIndex ?? this.wordIndex,
      round: round ?? this.round,
      isAnswered: isAnswered ?? this.isAnswered,
      wrongPicks: wrongPicks ?? this.wrongPicks,
      mistakes: mistakes ?? this.mistakes,
    );
  }
}
