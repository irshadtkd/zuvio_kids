import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/utils/feedback_voice_bank.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/utils/kid_voice_lines.dart';
import 'package:zuvio_kids/core/widgets/fitted_tiles.dart';
import 'package:zuvio_kids/core/widgets/kid_nudge.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_memory_notifier.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_provider.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_memory_card.dart';
import 'package:zuvio_kids/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/kid_guide_banner.dart';

/// Turn over two cards at a time and find every pair of animals.
/// Layer: Presentation Widget
class AdventureMemoryView extends ConsumerStatefulWidget {
  const AdventureMemoryView({
    super.key,
    required this.hint,
    required this.onRightAnswer,
    required this.onFinished,
  });

  /// Shown in the friend's speech bubble.
  final String hint;
  final VoidCallback onRightAnswer;

  /// Called with the stars won.
  final ValueChanged<int> onFinished;

  @override
  ConsumerState<AdventureMemoryView> createState() =>
      _AdventureMemoryViewState();
}

class _AdventureMemoryViewState extends ConsumerState<AdventureMemoryView> {
  /// Long enough to look at two different cards and remember them.
  static const Duration _lookTime = Duration(milliseconds: 1300);
  static const Duration _celebration = Duration(milliseconds: 1600);
  static const double _maxCardSize = 170;

  Timer? _timer;

  AdventureMemoryNotifier get _game =>
      ref.read(adventureMemoryNotifierProvider.notifier);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onCardTapped(int card) {
    final flip = _game.flip(card);
    if (flip == CardFlip.ignored) return;

    final sound = KidSoundService.instance;
    final state = ref.read(adventureMemoryNotifierProvider);
    final animal = state.deck[card];
    switch (flip) {
      case CardFlip.ignored:
        break;
      case CardFlip.first:
        sound
          ..playEffect(KidEffect.pop)
          ..speak(animal);
      case CardFlip.noPair:
        sound
          ..playEffect(KidEffect.pop)
          ..speak(animal);
        _timer = Timer(_lookTime, _game.hideOpenCards);
      case CardFlip.pair:
        widget.onRightAnswer();
        sound
          ..playEffect(KidEffect.correct)
          ..speak(
            KidVoiceLines.foundPair(FeedbackVoiceBank.randomCheer(), animal),
          );
        if (state.isFinished) _timer = Timer(_celebration, _finish);
    }
  }

  void _finish() {
    // Does nothing while the screen slides away
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
    widget.onFinished(ref.read(adventureMemoryNotifierProvider).stars);
  }

  void _repeatInstruction() =>
      KidSoundService.instance.speak(KidVoiceLines.memoryGame);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adventureMemoryNotifierProvider);

    return KidNudge(
      enabled: !state.isFinished,
      onIdle: _repeatInstruction,
      child: Column(
        children: [
          KidGuideBanner(
            friendAvatar: ref.watch(friendAvatarProvider),
            text: widget.hint,
            voice: KidVoiceLines.memoryGame,
          ),
          const SizedBox(height: AppSizes.gapM),
          Expanded(
            child: FittedTiles(
              count: state.deck.length,
              maxTileSize: _maxCardSize,
              tileBuilder: (index, size) => KidPopIn(
                index: index,
                child: AdventureMemoryCard(
                  animalId: state.deck[index],
                  size: size,
                  isFaceUp: state.isFaceUp(index),
                  isFound: state.found.contains(index),
                  onTap: () => _onCardTapped(index),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
