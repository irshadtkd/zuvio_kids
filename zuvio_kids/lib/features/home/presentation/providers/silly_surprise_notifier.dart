import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/features/home/domain/entities/silly_surprise.dart';
import 'package:zuvio_kids/features/home/presentation/providers/silly_surprise_provider.dart';

/// One monster acting out one surprise.
/// Layer: Presentation
class SillyShow {
  const SillyShow({
    required this.monster,
    required this.surprise,
    required this.number,
    required this.isRevealed,
  });

  final SillyMonster monster;
  final SillySurprise surprise;

  /// Different for every show, so the same card can start again.
  final int number;

  /// False while the child is still guessing a riddle.
  final bool isRevealed;
}

/// Lets one Home monster at a time be silly.
/// Layer: Presentation
class SillySurpriseNotifier extends Notifier<SillyShow?> {
  /// Shortest time a picture stays up, even with the sound off.
  static const Duration shortestLook = Duration(milliseconds: 2400);

  /// Time to shout out the answer to a riddle.
  static const Duration guessTime = Duration(seconds: 2);

  /// Moves on if the device never reports that it stopped talking.
  static const Duration _longestSpeech = Duration(seconds: 12);

  Timer? _pauseTimer;

  /// Goes up whenever a show starts or is stopped, so an older one that is
  /// still waiting knows it was replaced.
  int _number = 0;

  @override
  SillyShow? build() {
    ref.onDispose(() {
      _number++;
      _pauseTimer?.cancel();
    });
    return null;
  }

  /// Starts a new surprise, replacing any other one.
  Future<void> play(SillyMonster monster) async {
    final number = ++_number;
    final surprise = ref.read(sillySurpriseDataProvider).next(monster);
    final sound = KidSoundService.instance;

    state = SillyShow(
      monster: monster,
      surprise: surprise,
      number: number,
      isRevealed: !surprise.isRiddle,
    );
    sound.playEffect(KidEffect.pop);
    final animalId = surprise.animalId;
    await _sayAndWait(
      animalId == null
          ? sound.speak(surprise.line)
          : sound.speakThenAnimalSound(surprise.line, animalId),
    );
    if (number != _number) return;

    final answerLine = surprise.answerLine;
    if (answerLine != null) {
      await _pause(guessTime);
      if (number != _number) return;

      state = SillyShow(
        monster: monster,
        surprise: surprise,
        number: number,
        isRevealed: true,
      );
      sound.playEffect(KidEffect.correct);
      await _sayAndWait(sound.speak(answerLine));
      if (number != _number) return;
    }
    state = null;
  }

  /// Ends the show quietly, before another screen opens.
  void stop() {
    if (state == null) return;
    _number++;
    _pauseTimer?.cancel();
    KidSoundService.instance.stop();
    state = null;
  }

  /// Waits for [speech] to end, but at least for [shortestLook].
  Future<void> _sayAndWait(Future<void> speech) => Future.wait<void>([
        speech.timeout(_longestSpeech, onTimeout: () {}),
        _pause(shortestLook),
      ]);

  /// Waits for [length]. Starting another pause cancels this one for good.
  Future<void> _pause(Duration length) {
    final completer = Completer<void>();
    _pauseTimer?.cancel();
    _pauseTimer = Timer(length, completer.complete);
    return completer.future;
  }
}
