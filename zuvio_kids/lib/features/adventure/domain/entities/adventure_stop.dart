/// The kinds of game found along the Adventure Path.
enum AdventureActivity {
  /// Tap the picture that is not like the others.
  oddOneOut,

  /// Tap what comes next in a row of pictures.
  pattern,

  /// Tap the letter an animal's name starts with.
  firstLetter,

  /// Tap the group with the most animals.
  whichHasMore,

  /// Turn over cards and find the pairs.
  memory,
}

/// One step on the Adventure Path. Finishing it opens the next one.
/// Layer: Domain (pure Dart)
class AdventureStop {
  const AdventureStop({
    required this.number,
    required this.activity,
    required this.chapter,
    required this.animalId,
  });

  /// Position on the path, starting from 1.
  final int number;
  final AdventureActivity activity;

  /// 1, 2 or 3. Every chapter has the same kinds of game, but harder.
  final int chapter;

  /// The animal that waits at this step.
  final String animalId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdventureStop && number == other.number;

  @override
  int get hashCode => number.hashCode;
}

/// The whole path, in the order children walk it.
/// Layer: Domain (pure Dart)
abstract final class AdventurePath {
  static const List<String> _animalIds = [
    'cat', 'frog', 'rabbit', 'hen', 'dog', //
    'monkey', 'parrot', 'fish', 'goat', 'zebra',
    'bear', 'peacock', 'giraffe', 'elephant', 'lion',
  ];

  static final List<AdventureStop> stops = List.unmodifiable([
    for (var i = 0; i < _animalIds.length; i++)
      AdventureStop(
        number: i + 1,
        activity:
            AdventureActivity.values[i % AdventureActivity.values.length],
        chapter: i ~/ AdventureActivity.values.length + 1,
        animalId: _animalIds[i],
      ),
  ]);

  /// The first step without stars, or the last one when all are finished.
  static AdventureStop nextStop(Map<int, int> starsByStop) => stops.firstWhere(
        (stop) => !starsByStop.containsKey(stop.number),
        orElse: () => stops.last,
      );

  /// True once the step before [stop] has been finished.
  static bool isOpen(AdventureStop stop, Map<int, int> starsByStop) =>
      stop.number == 1 ||
      starsByStop.containsKey(stop.number) ||
      starsByStop.containsKey(stop.number - 1);
}
