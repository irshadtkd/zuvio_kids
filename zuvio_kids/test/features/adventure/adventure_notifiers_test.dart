import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/providers/star_points_provider.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_stop.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_memory_notifier.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_provider.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_session_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ProviderContainer createContainer({Map<String, Object> saved = const {}}) {
    SharedPreferences.setMockInitialValues(saved);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  group('path', () {
    test('only the first step is open at the start', () {
      final open = AdventurePath.stops
          .where((stop) => AdventurePath.isOpen(stop, const {}));
      expect(open.map((stop) => stop.number), [1]);
      expect(AdventurePath.nextStop(const {}).number, 1);
    });

    test('finishing a step opens the next one', () {
      const stars = {1: 3, 2: 1};
      expect(AdventurePath.isOpen(AdventurePath.stops[2], stars), isTrue);
      expect(AdventurePath.isOpen(AdventurePath.stops[3], stars), isFalse);
      expect(AdventurePath.nextStop(stars).number, 3);
    });

    test('a finished path stays on the last step', () {
      final stars = {for (final stop in AdventurePath.stops) stop.number: 1};
      expect(AdventurePath.nextStop(stars), AdventurePath.stops.last);
    });
  });

  test('finishing a step saves its stars and gives points once', () async {
    final container = createContainer();
    final session = container.read(adventureSessionProvider.notifier)
      ..start(AdventurePath.stops.first);

    await session.finish(2);
    await session.finish(3);

    expect(container.read(adventureProgressNotifierProvider).value, {1: 2});
    expect(
      container.read(starPointsNotifierProvider).value,
      AdventureSessionNotifier.pointsPerStop,
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(CommonKeys.prefAdventureStars), ['1:2']);
  });

  test('playing again never loses stars', () async {
    final container = createContainer(
      saved: {
        CommonKeys.prefAdventureStars: ['1:3', 'broken'],
      },
    );
    final progress =
        container.read(adventureProgressNotifierProvider.notifier);
    expect(
      await container.read(adventureProgressNotifierProvider.future),
      {1: 3},
    );

    await progress.record(1, 1);
    expect(container.read(adventureProgressNotifierProvider).value, {1: 3});

    await progress.clear();
    expect(container.read(adventureProgressNotifierProvider).value, isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(CommonKeys.prefAdventureStars), isFalse);
  });

  test('a quiz counts mistakes and waits for the right answer', () {
    final container = createContainer();
    container.listen(adventureQuizNotifierProvider, (_, _) {});
    final quiz = container.read(adventureQuizNotifierProvider.notifier);
    final question = container.read(adventureQuizNotifierProvider).question;
    final wrong = question.answerIndex == 0 ? 1 : 0;

    expect(quiz.pick(wrong), isFalse);
    expect(quiz.pick(wrong), isNull);
    quiz.nextRound();
    expect(container.read(adventureQuizNotifierProvider).index, 0);

    expect(quiz.pick(question.answerIndex), isTrue);
    quiz.nextRound();
    final state = container.read(adventureQuizNotifierProvider);
    expect(state.index, 1);
    expect(state.mistakes, 1);
    expect(state.wrongPicks, isEmpty);
  });

  test('matching pairs keeps pairs open and turns others back', () {
    final container = createContainer();
    final memoryStop = AdventurePath.stops
        .firstWhere((stop) => stop.activity == AdventureActivity.memory);
    container.read(adventureSessionProvider.notifier).start(memoryStop);
    container.listen(adventureMemoryNotifierProvider, (_, _) {});
    final game = container.read(adventureMemoryNotifierProvider.notifier);
    final deck = container.read(adventureMemoryNotifierProvider).deck;

    final twin = deck.lastIndexOf(deck.first);
    final other = deck.indexWhere((animal) => animal != deck.first);

    expect(game.flip(0), CardFlip.first);
    expect(game.flip(0), CardFlip.ignored);
    expect(game.flip(other), CardFlip.noPair);
    expect(game.flip(twin), CardFlip.ignored);
    game.hideOpenCards();

    expect(game.flip(0), CardFlip.first);
    expect(game.flip(twin), CardFlip.pair);
    final state = container.read(adventureMemoryNotifierProvider);
    expect(state.found, {0, twin});
    expect(state.open, isEmpty);
    expect(state.misses, 1);
  });
}
