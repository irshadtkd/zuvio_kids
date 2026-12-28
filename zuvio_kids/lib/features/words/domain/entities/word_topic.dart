/// A Home card that opens a few word topics.
enum WordWorld { food, around }

/// A set of picture words to learn together.
/// Layer: Domain (pure Dart)
enum WordTopic {
  fruits(WordWorld.food, '🍎🍌🍇'),
  vegetables(WordWorld.food, '🥕🌽🍅'),
  meals(WordWorld.food, '🍚🥛🎂'),
  vehicles(WordWorld.around, '🚗🚌🚀'),
  body(WordWorld.around, '👀👃✋'),
  clothes(WordWorld.around, '👕👗👟');

  const WordTopic(this.world, this.pictures);

  final WordWorld world;

  /// Shown on the topic's card.
  final String pictures;

  static List<WordTopic> of(WordWorld world) =>
      [for (final topic in values) if (topic.world == world) topic];
}
