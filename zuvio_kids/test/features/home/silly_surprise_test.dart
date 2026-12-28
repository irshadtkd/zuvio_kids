import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/features/home/data/datasources/silly_surprise_data.dart';
import 'package:zuvio_kids/features/home/domain/entities/silly_surprise.dart';
import 'package:zuvio_kids/features/home/presentation/providers/silly_surprise_notifier.dart';
import 'package:zuvio_kids/features/home/presentation/providers/silly_surprise_provider.dart';

void main() {
  group('surprises', () {
    for (final monster in SillyMonster.values) {
      test('${monster.name} tells everything once before repeating', () {
        final all = SillySurpriseData.allFor(monster);
        final data = SillySurpriseData();
        final told = [for (var i = 0; i < all.length; i++) data.next(monster)];

        expect(told.toSet(), all.toSet());
        expect(all.map((surprise) => surprise.line).toSet(),
            hasLength(all.length));
        // It can be asked for ever more
        expect(all, contains(data.next(monster)));
      });

      test('${monster.name} always has something to show', () {
        for (final surprise in SillySurpriseData.allFor(monster)) {
          expect(surprise.line, isNotEmpty);
          expect(surprise.emoji ?? surprise.animalId, isNotNull);
          expect(surprise.isRiddle, monster == SillyMonster.puzzles);
          expect(surprise.colorId != null, monster == SillyMonster.colors);
        }
      });
    }

    test('the alphabet monster knows all 26 letters', () {
      final letters = SillySurpriseData.allFor(SillyMonster.alphabet)
          .map((surprise) => surprise.symbol)
          .toSet();
      expect(letters, {
        for (var i = 0; i < 26; i++) String.fromCharCode(65 + i),
      });
    });

    test('hiccups match the number shown', () {
      for (final surprise in SillySurpriseData.allFor(SillyMonster.numbers)) {
        final hiccups = 'Hic!'.allMatches(surprise.line).length;
        if (hiccups > 0) expect('$hiccups', surprise.symbol);
      }
    });

    test('every animal has a picture and a sound', () {
      for (final surprise in SillySurpriseData.allFor(SillyMonster.animals)) {
        final id = surprise.animalId;
        expect(File('${CommonKeys.assetsAnimals}$id.svg').existsSync(), isTrue);
        expect(
          Directory('${CommonKeys.assetsAudio}animals')
              .listSync()
              .any((file) => file.path.contains('$id.')),
          isTrue,
          reason: id,
        );
      }
    });
  });

  group('shows', () {
    setUp(() => KidSoundService.instance.setMuted(true));

    SillyShow? showIn(ProviderContainer container) =>
        container.read(sillySurpriseNotifierProvider);

    // Widget tests run on a fake clock, so nothing really has to wait
    testWidgets('a surprise ends by itself', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(sillySurpriseNotifierProvider.notifier)
          .play(SillyMonster.numbers);
      expect(showIn(container)?.monster, SillyMonster.numbers);
      expect(showIn(container)?.isRevealed, isTrue);

      await tester.pump(SillySurpriseNotifier.shortestLook);
      await tester.pump();
      expect(showIn(container), isNull);
    });

    testWidgets('a riddle waits before it shows the answer', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(sillySurpriseNotifierProvider.notifier)
          .play(SillyMonster.puzzles);
      await tester.pump(SillySurpriseNotifier.shortestLook);
      await tester.pump();
      expect(showIn(container)?.isRevealed, isFalse);

      await tester.pump(SillySurpriseNotifier.guessTime);
      await tester.pump();
      expect(showIn(container)?.isRevealed, isTrue);

      await tester.pump(SillySurpriseNotifier.shortestLook);
      await tester.pump();
      expect(showIn(container), isNull);
    });

    testWidgets('only one monster is silly at a time', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(sillySurpriseNotifierProvider.notifier)
        ..play(SillyMonster.puzzles);

      await tester.pump(const Duration(seconds: 1));
      notifier.play(SillyMonster.shapes);
      final second = showIn(container);
      expect(second?.monster, SillyMonster.shapes);

      // The first show would have moved on by now
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pump();
      expect(showIn(container), same(second));

      notifier.stop();
      expect(showIn(container), isNull);
      await tester.pump(const Duration(seconds: 5));
      expect(showIn(container), isNull);
    });
  });
}
