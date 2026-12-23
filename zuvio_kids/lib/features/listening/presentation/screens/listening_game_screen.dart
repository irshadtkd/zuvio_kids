import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/feedback_voice_bank.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/utils/kid_voice_lines.dart';
import 'package:zuvio_kids/core/widgets/animated_kid_background.dart';
import 'package:zuvio_kids/core/widgets/kid_back_button.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_confetti_overlay.dart';
import 'package:zuvio_kids/core/widgets/kid_nudge.dart';
import 'package:zuvio_kids/core/widgets/kid_progress_trail.dart';
import 'package:zuvio_kids/features/listening/domain/entities/listening_question.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_notifier.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_provider.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_state.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/counting_scene.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/listening_options_board.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/listening_result_view.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/repeat_after_me_view.dart';
import 'package:zuvio_kids/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/kid_friend_bubble.dart';

/// Listen & Play: a friend asks, and the child finds, counts or repeats.
/// Rounds move on by themselves, so there is nothing to read.
/// Layer: Presentation Screen
class ListeningGameScreen extends ConsumerStatefulWidget {
  const ListeningGameScreen({super.key});

  @override
  ConsumerState<ListeningGameScreen> createState() =>
      _ListeningGameScreenState();
}

class _ListeningGameScreenState extends ConsumerState<ListeningGameScreen> {
  /// Shortest time a celebration stays on screen, even with the sound off.
  static const Duration _celebration = Duration(milliseconds: 1600);

  /// Time the child has to say a word out loud.
  static const Duration _sayTime = Duration(seconds: 3);

  /// Moves the game along if the device never reports that it stopped talking.
  static const Duration _longestSpeech = Duration(seconds: 9);

  final _confettiKey = GlobalKey<KidConfettiOverlayState>();
  Timer? _pauseTimer;

  /// Goes up whenever the friend starts something new, so older steps that
  /// are still waiting know they were replaced.
  int _step = 0;
  bool _isMovingOn = false;
  bool _isChildsTurn = false;

  ListeningNotifier get _game => ref.read(listeningNotifierProvider.notifier);

  @override
  void initState() {
    super.initState();
    _askAfterFrame();
  }

  @override
  void dispose() {
    _pauseTimer?.cancel();
    super.dispose();
  }

  void _askAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _ask();
    });
  }

  /// Says the current question. Also used to repeat it.
  Future<void> _ask() async {
    final state = ref.read(listeningNotifierProvider);
    if (_isMovingOn || state.isFinished) return;

    final question = state.question;
    final sound = KidSoundService.instance;
    switch (question.activity) {
      case ListeningActivity.find:
      case ListeningActivity.count:
        await sound.speak(question.prompt);
      case ListeningActivity.whoSays:
        await sound.speakThenAnimalSound(question.prompt, question.answer.id);
      case ListeningActivity.repeat:
        await _playRepeatRound(question);
    }
  }

  Future<void> _playRepeatRound(ListeningQuestion question) async {
    final step = ++_step;
    if (_isChildsTurn) setState(() => _isChildsTurn = false);

    await _sayAndWait(KidSoundService.instance.speak(question.prompt));
    if (_isReplaced(step)) return;

    setState(() => _isChildsTurn = true);
    await _pause(_sayTime);
    if (_isReplaced(step)) return;

    setState(() => _isChildsTurn = false);
    KidSoundService.instance.playEffect(KidEffect.correct);
    await _celebrateAndMoveOn(
      KidVoiceLines.repeated(
        FeedbackVoiceBank.randomCheer(),
        question.answer.spokenName,
      ),
      animalId: question.answer.id,
    );
  }

  void _onPicked(ListeningItem item) {
    if (_isMovingOn) return;
    final question = ref.read(listeningNotifierProvider).question;
    final isRight = _game.pick(item);
    if (isRight == null) return;

    if (isRight) {
      _praise(question);
    } else {
      _helpAfterMistake(question, item);
    }
  }

  void _praise(ListeningQuestion question) {
    final cheer = FeedbackVoiceBank.randomCheer();
    final name = question.answer.spokenName;
    final isAnimal = question.answer.kind == ListeningItemKind.animal;

    if (isAnimal) {
      _celebrateAndMoveOn(
        KidVoiceLines.foundAnimal(cheer, name),
        animalId: question.answer.id,
      );
    } else if (question.activity == ListeningActivity.count) {
      _celebrateAndMoveOn(KidVoiceLines.counted(cheer, name));
    } else {
      _celebrateAndMoveOn(FeedbackVoiceBank.randomCorrect());
    }
  }

  void _helpAfterMistake(ListeningQuestion question, ListeningItem picked) {
    final sound = KidSoundService.instance;
    if (question.activity == ListeningActivity.count) {
      sound.speak(KidVoiceLines.countAgain);
      return;
    }

    final needsThe = picked.kind == ListeningItemKind.animal ||
        picked.kind == ListeningItemKind.shape;
    final name = needsThe ? 'the ${picked.spokenName}' : picked.spokenName;
    final line = '${KidVoiceLines.thatIs(name)} ${question.prompt}';
    if (question.activity == ListeningActivity.whoSays) {
      sound.speakThenAnimalSound(line, question.answer.id);
    } else {
      sound.speak(line);
    }
  }

  Future<void> _celebrateAndMoveOn(String line, {String? animalId}) async {
    final step = ++_step;
    _isMovingOn = true;
    _confettiKey.currentState?.smallBurst();

    final sound = KidSoundService.instance;
    await _sayAndWait(
      animalId == null
          ? sound.speak(line)
          : sound.speakThenAnimalSound(line, animalId),
    );
    if (_isReplaced(step)) return;
    await _game.next();
  }

  /// Waits for [speech] to end, but at least for [_celebration].
  Future<void> _sayAndWait(Future<void> speech) => Future.wait<void>([
        speech.timeout(_longestSpeech, onTimeout: () {}),
        _pause(_celebration),
      ]);

  /// Waits for [length]. Starting another pause, or leaving the screen,
  /// cancels this one for good.
  Future<void> _pause(Duration length) {
    final completer = Completer<void>();
    _pauseTimer?.cancel();
    _pauseTimer = Timer(length, completer.complete);
    return completer.future;
  }

  bool _isReplaced(int step) => !mounted || step != _step;

  void _onGameChanged(ListeningState? previous, ListeningState next) {
    if (next.isFinished && !(previous?.isFinished ?? false)) {
      _celebrateGame(next.newStickerId);
    } else if (previous?.question != next.question) {
      setState(() {
        _isMovingOn = false;
        _isChildsTurn = false;
      });
      _askAfterFrame();
    }
  }

  void _celebrateGame(String? stickerId) {
    final cheer = FeedbackVoiceBank.randomCelebration();
    _confettiKey.currentState?.burst();
    KidSoundService.instance
      ..playEffect(KidEffect.win)
      ..speak(
        stickerId == null ? cheer : KidVoiceLines.wonSticker(cheer, stickerId),
      );
  }

  /// Ends the game quietly. The screen lives on for a moment while it slides
  /// away, and must not start the next round then.
  void _leave() {
    _isMovingOn = true;
    _step++;
    KidSoundService.instance.stop();
  }

  void _toggleSound() {
    setState(KidSoundService.instance.toggleMute);
    if (!KidSoundService.instance.isMuted) _ask();
  }

  String _hint(AppLocalizations l10n, ListeningActivity activity) {
    if (KidSoundService.instance.isMuted) return l10n.listeningUnmuteHint;
    return switch (activity) {
      ListeningActivity.find ||
      ListeningActivity.whoSays =>
        l10n.listeningTapHint,
      ListeningActivity.count => l10n.listeningCountHint,
      ListeningActivity.repeat => l10n.listeningSayHint,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(listeningNotifierProvider);
    ref.listen(listeningNotifierProvider, _onGameChanged);

    return PopScope<Object?>(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _leave();
      },
      child: Scaffold(
        backgroundColor: context.themePalette.scaffoldBackground,
        body: AnimatedKidBackground(
          child: Stack(
            children: [
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingM),
                  child: Column(
                    children: [
                      _TopBar(
                        roundCount: state.questions.length,
                        currentRound: state.index,
                        onToggleSound: _toggleSound,
                      ),
                      const SizedBox(height: AppSizes.gapM),
                      if (state.isFinished)
                        Expanded(
                          child: ListeningResultView(
                            stickerId: state.newStickerId,
                            onPlayAgain: _game.start,
                          ),
                        )
                      else
                        Expanded(
                          child: KidNudge(
                            key: ObjectKey(state.question),
                            enabled: !state.isAnswered &&
                                state.question.activity !=
                                    ListeningActivity.repeat,
                            onIdle: _ask,
                            child: Column(
                              children: [
                                KidBounce(
                                  child: GestureDetector(
                                    onTap: _ask,
                                    child: KidFriendBubble(
                                      friendAvatar:
                                          ref.watch(friendAvatarProvider),
                                      text:
                                          _hint(l10n, state.question.activity),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSizes.gapM),
                                Expanded(child: _buildRound(state)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              KidConfettiOverlay(key: _confettiKey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRound(ListeningState state) {
    final question = state.question;
    final countedAnimalId = question.countedAnimalId;

    if (question.activity == ListeningActivity.repeat) {
      return RepeatAfterMeView(
        item: question.answer,
        isChildsTurn: _isChildsTurn,
        turnLength: _sayTime,
      );
    }
    if (countedAnimalId == null) {
      return ListeningOptionsBoard(state: state, onPicked: _onPicked);
    }
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: CountingScene(
            // A wrong answer starts the counting again
            key: ValueKey(state.wrongPicks.length),
            animalId: countedAnimalId,
            count: int.parse(question.answer.id),
          ),
        ),
        const SizedBox(height: AppSizes.gapM),
        Expanded(
          flex: 2,
          child: ListeningOptionsBoard(
            state: state,
            onPicked: _onPicked,
            maxTileSize: 120,
          ),
        ),
      ],
    );
  }
}

/// Back button, round stars and sound button.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.roundCount,
    required this.currentRound,
    required this.onToggleSound,
  });

  final int roundCount;
  final int currentRound;
  final VoidCallback onToggleSound;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isMuted = KidSoundService.instance.isMuted;

    return Row(
      children: [
        KidBackButton(onTap: () => Navigator.pop(context)),
        const SizedBox(width: AppSizes.gapM),
        Expanded(
          child: Center(
            child: KidProgressTrail(
              total: roundCount,
              currentIndex: currentRound,
            ),
          ),
        ),
        const SizedBox(width: AppSizes.gapM),
        KidBounce(
          child: GestureDetector(
            onTap: onToggleSound,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: context.themePalette.highlight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                color: AppColors.navy,
                size: 26,
                semanticLabel: isMuted ? l10n.btnUnmute : l10n.btnMute,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
