/// One picture word, such as a banana.
/// Layer: Domain (pure Dart)
class WordItem {
  const WordItem(this.name, this.picture, this.line);

  /// In lower case, as it is said inside a sentence.
  final String name;
  final String picture;

  /// Funny sentence that introduces the word.
  final String line;

  /// The name as it is written under the picture.
  String get label => name[0].toUpperCase() + name.substring(1);
}

/// "Can you find the banana?", with pictures to choose from.
/// Layer: Domain (pure Dart)
class WordQuestion {
  const WordQuestion({required this.options, required this.answerIndex});

  final List<WordItem> options;
  final int answerIndex;

  WordItem get answer => options[answerIndex];
}
