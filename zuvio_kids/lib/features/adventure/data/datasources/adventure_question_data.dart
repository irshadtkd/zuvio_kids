import 'dart:math';

import 'package:zuvio_kids/features/adventure/domain/entities/adventure_question.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_stop.dart';

/// Makes up fresh games for the steps of the Adventure Path.
/// Layer: Data
class AdventureQuestionData {
  AdventureQuestionData({Random? random}) : _random = random ?? Random();

  static const int roundsPerStop = 5;

  static const List<String> animalIds = [
    'cat', 'dog', 'cow', 'hen', 'lion', //
    'elephant', 'monkey', 'horse', 'goat', 'frog',
    'rabbit', 'parrot', 'fish', 'tiger', 'bear',
    'giraffe', 'zebra', 'deer', 'peacock', 'camel',
  ];

  static const List<String> ballColorIds = [
    'red', 'yellow', 'green', 'blue', 'purple', //
  ];

  /// Animals whose plural is not simply the name with an "s".
  static const Map<String, String> _plurals = {'fish': 'fish', 'deer': 'deer'};

  /// Letters that look alike, for the hardest "odd one out" games.
  static const List<(String, String)> _lookAlikes = [
    ('b', 'd'), ('p', 'q'), ('M', 'W'), ('E', 'F'), ('O', 'Q'), ('n', 'u'), //
  ];

  /// Repeating parts of the patterns in each chapter.
  static const Map<int, List<String>> _patternUnits = {
    1: ['AB'],
    2: ['AAB', 'ABB'],
    3: ['ABC', 'AABB'],
  };

  final Random _random;

  /// Creates the rounds for any step except [AdventureActivity.memory].
  List<AdventureQuestion> createRounds(AdventureStop stop) {
    // A different animal for every round
    final animals = _shuffled(animalIds);
    final lookAlikes = _shuffled(_lookAlikes);

    return [
      for (var i = 0; i < roundsPerStop; i++)
        switch (stop.activity) {
          AdventureActivity.oddOneOut => switch (stop.chapter) {
              1 => _oddAnimal(animals[i * 2], animals[i * 2 + 1]),
              2 => _oddKind(),
              _ => _oddLetter(lookAlikes[i]),
            },
          AdventureActivity.pattern => _pattern(stop.chapter),
          AdventureActivity.firstLetter =>
            _firstLetter(animals[i], stop.chapter + 1),
          AdventureActivity.whichHasMore =>
            _whichHasMore(animals[i], stop.chapter),
          AdventureActivity.memory =>
            throw ArgumentError.value(stop.activity, 'stop.activity'),
        },
    ];
  }

  /// Creates a shuffled deck of animal ids in which each one appears twice.
  List<String> createDeck(AdventureStop stop) {
    final pairs = switch (stop.chapter) { 1 => 3, 2 => 4, _ => 6 };
    final animals = _shuffled(animalIds).take(pairs);
    return _shuffled([...animals, ...animals]);
  }

  AdventureQuestion _oddAnimal(String same, String odd) => _oddOneOut(
        others: List.filled(2, AdventureItem.animal(same)),
        odd: AdventureItem.animal(odd),
      );

  /// Three of one kind and one of another, such as three animals and a ball.
  AdventureQuestion _oddKind() {
    final kinds = _shuffled(AdventureItemKind.values);
    return _oddOneOut(
      others: _items(kinds[0]).take(3).toList(),
      odd: _items(kinds[1]).first,
    );
  }

  AdventureQuestion _oddLetter((String, String) lookAlike) {
    final (first, second) = lookAlike;
    final isSwapped = _random.nextBool();
    return _oddOneOut(
      others: List.filled(5, AdventureItem.letter(isSwapped ? second : first)),
      odd: AdventureItem.letter(isSwapped ? first : second),
    );
  }

  AdventureQuestion _oddOneOut({
    required List<AdventureItem> others,
    required AdventureItem odd,
  }) {
    final options = _shuffled([...others, odd]);
    return AdventureQuestion(
      prompt: 'Look! Which one is different?',
      explanation: 'The ${odd.spokenName} is different!',
      options: options,
      answerIndex: options.indexOf(odd),
    );
  }

  AdventureQuestion _pattern(int chapter) {
    final units = _patternUnits[chapter] ?? _patternUnits.values.last;
    final unit = units[_random.nextInt(units.length)];
    final pool = _items(
      _random.nextBool() ? AdventureItemKind.ball : AdventureItemKind.animal,
    );

    AdventureItem itemAt(int position) =>
        pool[unit.codeUnitAt(position % unit.length) - 'A'.codeUnitAt(0)];

    // Short patterns are shown for longer, so the repeat is easy to see
    final shownCount =
        unit.length == 2 ? 4 + _random.nextInt(2) : unit.length * 2 - 1;
    final answer = itemAt(shownCount);
    final optionCount = chapter == 1 ? 2 : 3;
    final options = _shuffled(pool.take(optionCount).toList());

    return AdventureQuestion(
      prompt: 'Look at the row. What comes next?',
      explanation: 'The ${answer.spokenName} comes next!',
      shown: [for (var i = 0; i < shownCount; i++) itemAt(i)],
      options: options,
      answerIndex: options.indexOf(answer),
    );
  }

  AdventureQuestion _firstLetter(String animalId, int optionCount) {
    final letter = animalId[0].toUpperCase();
    final others = _shuffled([
      for (var i = 0; i < 26; i++) String.fromCharCode(65 + i),
    ]).where((other) => other != letter);
    final options = _shuffled([
      AdventureItem.letter(letter),
      for (final other in others.take(optionCount - 1))
        AdventureItem.letter(other),
    ]);

    return AdventureQuestion(
      prompt: 'This is the $animalId. Which letter does $animalId start with?',
      explanation: '${animalId[0]} is for $animalId!',
      shown: [AdventureItem.animal(animalId)],
      options: options,
      answerIndex: options.indexOf(AdventureItem.letter(letter)),
    );
  }

  AdventureQuestion _whichHasMore(String animalId, int chapter) {
    final plural = _plurals[animalId] ?? '${animalId}s';
    final highest = switch (chapter) { 1 => 5, 2 => 6, _ => 9 };
    final groupCount = chapter == 3 ? 3 : 2;
    // The first chapter keeps the groups clearly different
    final smallestGap = chapter == 1 ? 2 : 1;

    final most =
        highest - _random.nextInt(highest - smallestGap - groupCount + 2);
    final fewer = _shuffled([for (var i = 1; i <= most - smallestGap; i++) i]);
    final options = _shuffled([
      AdventureItem.animal(animalId, count: most),
      for (final count in fewer.take(groupCount - 1))
        AdventureItem.animal(animalId, count: count),
    ]);

    return AdventureQuestion(
      prompt: groupCount == 2
          ? 'Which one has more $plural?'
          : 'Which one has the most $plural?',
      explanation: 'It has $most $plural!',
      options: options,
      answerIndex: options.indexWhere((option) => option.count == most),
    );
  }

  /// Every item of [kind], in random order.
  List<AdventureItem> _items(AdventureItemKind kind) => _shuffled([
        ...switch (kind) {
          AdventureItemKind.animal => animalIds.map(AdventureItem.animal),
          AdventureItemKind.ball => ballColorIds.map(AdventureItem.ball),
          AdventureItemKind.letter => [
              for (var i = 0; i < 26; i++)
                AdventureItem.letter(String.fromCharCode(65 + i)),
            ],
        },
      ]);

  List<T> _shuffled<T>(List<T> items) => List.of(items)..shuffle(_random);
}
