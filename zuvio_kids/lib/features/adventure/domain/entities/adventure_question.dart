/// The kinds of pictures used in Adventure Path games.
enum AdventureItemKind { animal, letter, ball }

/// One picture: an animal, a letter or a colored ball. A [count] above one
/// shows a group of them.
/// Layer: Domain (pure Dart)
class AdventureItem {
  const AdventureItem({required this.kind, required this.id, this.count = 1});

  const AdventureItem.animal(String id, {int count = 1})
      : this(kind: AdventureItemKind.animal, id: id, count: count);

  const AdventureItem.letter(String id)
      : this(kind: AdventureItemKind.letter, id: id);

  const AdventureItem.ball(String colorId)
      : this(kind: AdventureItemKind.ball, id: colorId);

  final AdventureItemKind kind;

  /// Animal id, letter or color id.
  final String id;
  final int count;

  /// How the voice says it. Letters are spoken small, because the voice says
  /// "capital B" for "B".
  String get spokenName => switch (kind) {
        AdventureItemKind.animal => id,
        AdventureItemKind.letter => 'letter ${id.toLowerCase()}',
        AdventureItemKind.ball => '$id ball',
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdventureItem &&
          kind == other.kind &&
          id == other.id &&
          count == other.count;

  @override
  int get hashCode => Object.hash(kind, id, count);
}

/// One round of an Adventure Path game.
/// Layer: Domain (pure Dart)
class AdventureQuestion {
  const AdventureQuestion({
    required this.prompt,
    required this.explanation,
    required this.options,
    required this.answerIndex,
    this.shown = const [],
  });

  /// Said out loud to the child.
  final String prompt;

  /// Said after the right answer, so the child hears why it is right.
  final String explanation;

  /// Pictures above the choices: a row to continue, or an animal to name.
  final List<AdventureItem> shown;

  /// Pictures to choose from. Some may look the same, so the answer is a
  /// position in this list.
  final List<AdventureItem> options;
  final int answerIndex;

  AdventureItem get answer => options[answerIndex];
}
