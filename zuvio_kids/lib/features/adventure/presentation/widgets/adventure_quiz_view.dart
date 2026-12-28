import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/utils/feedback_voice_bank.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_nudge.dart';
import 'package:zuvio_kids/core/widgets/kid_progress_trail.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_provider.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_options_board.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_shown_row.dart';
import 'package:zuvio_kids/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/kid_friend_bubble.dart';

/// Five picture questions. Rounds move on by themselves, so there is nothing
/// to read.
/// Layer: Presentation Widget
class AdventureQuizView extends ConsumerStatefulWidget {
  const AdventureQuizView({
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
  ConsumerState<AdventureQuizView> createState() => _AdventureQuizViewState();
}

class _AdventureQuizViewState extends ConsumerState<AdventureQuizView> {
  /// Shortest time a celebration stays on screen, even with the sound off.
  static const Duration _celebration = Duration(milliseconds: 1600);

  /// Moves the game along if the device never reports that it stopped talking.
  static const Duration _longestSpeech = Duration(seconds: 9);

  Timer? _celebrationTimer;

  @override
  void initState() {
    super.initState();
    _askAfterFrame();
  }

  @override
  void dispose() {
    _celebrationTimer?.cancel();
    super.dispose();
  }

  void _askAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _ask();
    });
  }

  /// Says the current question. Also used to repeat it.
  void _ask() {
    final state = ref.read(adventureQuizNotifierProvider);
    if (state.isAnswered) return;
    KidSoundService.instance.speak(state.question.prompt);
  }

  void _onPicked(int option) {
    final isRight =
        ref.read(adventureQuizNotifierProvider.notifier).pick(option);
    if (isRight == null) return;

    final question = ref.read(adventureQuizNotifierProvider).question;
    if (isRight) {
      widget.onRightAnswer();
      _celebrateAndMoveOn(
        '${FeedbackVoiceBank.randomCheer()} ${question.explanation}',
      );
    } else {
      KidSoundService.instance.speak(
        '${FeedbackVoiceBank.randomEncourage()} ${question.prompt}',
      );
    }
  }

  Future<void> _celebrateAndMoveOn(String line) async {
    final celebrated = Completer<void>();
    _celebrationTimer?.cancel();
    _celebrationTimer = Timer(_celebration, celebrated.complete);
    await Future.wait<void>([
      KidSoundService.instance
          .speak(line)
          .timeout(_longestSpeech, onTimeout: () {}),
      celebrated.future,
    ]);
    // Also stops here while the screen slides away
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;

    final state = ref.read(adventureQuizNotifierProvider);
    if (state.isLastRound) {
      widget.onFinished(state.stars);
    } else {
      ref.read(adventureQuizNotifierProvider.notifier).nextRound();
      _askAfterFrame();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adventureQuizNotifierProvider);
    final question = state.question;

    return KidNudge(
      key: ValueKey(state.index),
      enabled: !state.isAnswered,
      onIdle: _ask,
      child: Column(
        children: [
          KidProgressTrail(
            total: state.questions.length,
            currentIndex: state.index,
          ),
          const SizedBox(height: AppSizes.gapM),
          KidBounce(
            child: GestureDetector(
              onTap: _ask,
              child: KidFriendBubble(
                friendAvatar: ref.watch(friendAvatarProvider),
                text: widget.hint,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.gapM),
          if (question.shown.isNotEmpty) ...[
            Expanded(
              flex: 2,
              child: AdventureShownRow(
                items: question.shown,
                answer: question.answer,
                isAnswered: state.isAnswered,
              ),
            ),
            const SizedBox(height: AppSizes.gapM),
          ],
          Expanded(
            flex: 3,
            child: AdventureOptionsBoard(state: state, onPicked: _onPicked),
          ),
        ],
      ),
    );
  }
}
