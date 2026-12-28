/// The monsters that live on the Home cards.
enum SillyMonster {
  alphabet,
  numbers,
  shapes,
  colors,
  animals,
  puzzles,
  food,
  world,
}

/// A funny little lesson that a monster on a Home card acts out.
/// Layer: Domain (pure Dart)
class SillySurprise {
  const SillySurprise({
    required this.line,
    this.symbol,
    this.emoji,
    this.animalId,
    this.colorId,
    this.answerLine,
  });

  /// Said out loud. For a riddle, this is the question.
  final String line;

  /// Letter or number shown on the monster's tummy.
  final String? symbol;

  /// Picture shown on the monster's tummy.
  final String? emoji;

  /// Animal shown on the tummy, whose sound is played after [line].
  final String? animalId;

  /// Color the monster turns into.
  final String? colorId;

  /// Said after the child has had time to guess. Null if it is not a riddle.
  final String? answerLine;

  bool get isRiddle => answerLine != null;
}
