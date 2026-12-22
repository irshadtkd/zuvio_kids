/// The kinds of things a child can be asked to find.
enum ListeningItemKind { animal, letter, number, color, shape }

/// What the child does in a round of Listen & Play.
enum ListeningActivity {
  /// Hear a name, tap the matching picture.
  find,

  /// Hear an animal sound, tap the animal that makes it.
  whoSays,

  /// Tap and count animals, then tap the number.
  count,

  /// Hear a word and say it out loud.
  repeat,
}

/// One thing shown in the game: an animal, letter, number, color or shape.
/// Layer: Domain (pure Dart)
class ListeningItem {
  const ListeningItem({
    required this.kind,
    required this.id,
    required this.spokenName,
  });

  final ListeningItemKind kind;

  /// Animal id, letter, digits, color id or shape id.
  final String id;

  /// How the voice says it (e.g. "lion", "seven", "circle").
  final String spokenName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ListeningItem && kind == other.kind && id == other.id;

  @override
  int get hashCode => Object.hash(kind, id);
}

/// One round of Listen & Play.
/// Layer: Domain (pure Dart)
class ListeningQuestion {
  const ListeningQuestion({
    required this.activity,
    required this.prompt,
    required this.answer,
    this.options = const [],
    this.countedAnimalId,
  });

  final ListeningActivity activity;

  /// Said out loud to the child.
  final String prompt;

  final ListeningItem answer;

  /// Pictures to choose from. Empty for [ListeningActivity.repeat].
  final List<ListeningItem> options;

  /// Which animal to count, for [ListeningActivity.count] only.
  final String? countedAnimalId;
}
