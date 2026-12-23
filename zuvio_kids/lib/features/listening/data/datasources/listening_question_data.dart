import 'dart:math';

import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/features/listening/domain/entities/listening_question.dart';

/// Builds a fresh set of Listen & Play rounds that suits the child's class.
/// Layer: Data
class ListeningQuestionData {
  ListeningQuestionData({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// Every animal, which is also every sticker that can be won.
  static const List<String> animalIds = [
    'cat', 'dog', 'cow', 'hen', 'lion', //
    'elephant', 'monkey', 'horse', 'goat', 'frog',
    'rabbit', 'parrot', 'fish', 'tiger', 'bear',
    'giraffe', 'zebra', 'deer', 'peacock', 'camel',
  ];

  /// Animals with sounds that are easy to tell apart by ear.
  static const List<String> _soundAnimalIds = [
    'cat', 'dog', 'cow', 'hen', 'lion', //
    'elephant', 'monkey', 'horse', 'goat', 'frog',
  ];

  /// Animals whose plural is not simply the name with an "s".
  static const Map<String, String> _plurals = {'fish': 'fish', 'deer': 'deer'};

  static const List<String> _colorIds = [
    'red', 'yellow', 'green', 'blue', 'orange', 'purple', 'pink', //
  ];

  static const List<String> _shapeIds = [
    'circle', 'square', 'triangle', 'star', 'heart', 'oval', 'rectangle', //
  ];

  static const List<String> numberWords = [
    'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', //
    'eight', 'nine', 'ten', 'eleven', 'twelve', 'thirteen', 'fourteen',
    'fifteen', 'sixteen', 'seventeen', 'eighteen', 'nineteen', 'twenty',
  ];

  /// Creates six rounds. The first is always an easy "find the animal".
  List<ListeningQuestion> createGame(String studentClass) {
    final level = _Level.forClass(studentClass);

    final later = [
      _repeat(),
      _whoSays(level),
      _find(_animals(animalIds), level),
      _count(level),
      _find(_learningItems(level), level),
    ]..shuffle(_random);

    return [_find(_animals(animalIds), level), ...later];
  }

  /// Letters, numbers, colors or shapes, chosen at random.
  List<ListeningItem> _learningItems(_Level level) {
    switch (_random.nextInt(4)) {
      case 0:
        return _letters(level.letterCount);
      case 1:
        return _numbers(level.highestNumber);
      case 2:
        return [
          for (final id in _colorIds.take(level.colorCount))
            ListeningItem(
              kind: ListeningItemKind.color,
              id: id,
              spokenName: id,
            ),
        ];
      default:
        return [
          for (final id in _shapeIds.take(level.shapeCount))
            ListeningItem(
              kind: ListeningItemKind.shape,
              id: id,
              spokenName: id,
            ),
        ];
    }
  }

  ListeningQuestion _find(List<ListeningItem> pool, _Level level) {
    final options = _pick(pool, level.optionCount);
    final answer = options[_random.nextInt(options.length)];
    final name = answer.spokenName;

    final prompt = switch (answer.kind) {
      ListeningItemKind.animal => 'Can you find the $name?',
      ListeningItemKind.letter => 'Where is the letter $name?',
      ListeningItemKind.number => 'Can you find number $name?',
      ListeningItemKind.color => 'Tap the color $name!',
      ListeningItemKind.shape => 'Which one is the $name?',
    };

    return ListeningQuestion(
      activity: ListeningActivity.find,
      prompt: prompt,
      answer: answer,
      options: options,
    );
  }

  ListeningQuestion _whoSays(_Level level) {
    final options = _pick(_animals(_soundAnimalIds), level.optionCount);
    return ListeningQuestion(
      activity: ListeningActivity.whoSays,
      prompt: 'Listen! Who makes this sound?',
      answer: options[_random.nextInt(options.length)],
      options: options,
    );
  }

  ListeningQuestion _count(_Level level) {
    final animal = animalIds[_random.nextInt(animalIds.length)];
    // Counting just one animal is no fun, so start from two
    final count = 2 + _random.nextInt(level.highestCount - 1);
    final numbers = _numbers(level.highestCount);
    final answer = numbers[count - 1];
    final others = numbers.where((n) => n != answer).toList()
      ..shuffle(_random);

    return ListeningQuestion(
      activity: ListeningActivity.count,
      prompt: 'How many ${_plurals[animal] ?? '${animal}s'}? '
          'Tap them and count!',
      answer: answer,
      options: [answer, ...others.take(level.optionCount - 1)]
        ..shuffle(_random),
      countedAnimalId: animal,
    );
  }

  ListeningQuestion _repeat() {
    final animal = _pick(_animals(_soundAnimalIds), 1).first;
    final article = animal.id == 'elephant' ? 'an' : 'a';
    return ListeningQuestion(
      activity: ListeningActivity.repeat,
      prompt: 'This is $article ${animal.spokenName}. Now you say it!',
      answer: animal,
    );
  }

  List<ListeningItem> _pick(List<ListeningItem> pool, int count) =>
      (List.of(pool)..shuffle(_random)).take(count).toList();

  List<ListeningItem> _animals(List<String> ids) => [
        for (final id in ids)
          ListeningItem(
            kind: ListeningItemKind.animal,
            id: id,
            spokenName: id,
          ),
      ];

  // Small letters are spoken, because the voice says "capital B" for "B"
  List<ListeningItem> _letters(int count) => [
        for (var i = 0; i < count; i++)
          ListeningItem(
            kind: ListeningItemKind.letter,
            id: String.fromCharCode(65 + i),
            spokenName: String.fromCharCode(97 + i),
          ),
      ];

  List<ListeningItem> _numbers(int highest) => [
        for (var i = 1; i <= highest; i++)
          ListeningItem(
            kind: ListeningItemKind.number,
            id: '$i',
            spokenName: numberWords[i],
          ),
      ];
}

/// How hard the game is for each class.
class _Level {
  const _Level({
    required this.optionCount,
    required this.highestCount,
    required this.highestNumber,
    required this.letterCount,
    required this.colorCount,
    required this.shapeCount,
  });

  factory _Level.forClass(String studentClass) => switch (studentClass) {
        CommonKeys.idClassPreKg => _preKg,
        CommonKeys.idClassUkg => _ukg,
        _ => _lkg,
      };

  static const _preKg = _Level(
    optionCount: 2,
    highestCount: 3,
    highestNumber: 5,
    letterCount: 8,
    colorCount: 4,
    shapeCount: 5,
  );
  static const _lkg = _Level(
    optionCount: 3,
    highestCount: 5,
    highestNumber: 10,
    letterCount: 26,
    colorCount: 7,
    shapeCount: 6,
  );
  static const _ukg = _Level(
    optionCount: 4,
    highestCount: 8,
    highestNumber: 20,
    letterCount: 26,
    colorCount: 7,
    shapeCount: 7,
  );

  /// Pictures to choose from.
  final int optionCount;

  /// Most animals to count at once.
  final int highestCount;
  final int highestNumber;
  final int letterCount;
  final int colorCount;
  final int shapeCount;
}
