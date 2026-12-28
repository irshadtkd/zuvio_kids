import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/feedback_voice_bank.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/utils/kid_voice_lines.dart';
import 'package:zuvio_kids/core/widgets/animated_kid_background.dart';
import 'package:zuvio_kids/core/widgets/kid_back_button.dart';
import 'package:zuvio_kids/core/widgets/kid_confetti_overlay.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_stop.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_provider.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_session.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_memory_view.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_quiz_view.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_result_view.dart';

/// Plays one step of the Adventure Path, then shows its stars.
/// Layer: Presentation Screen
class AdventureGameScreen extends ConsumerStatefulWidget {
  const AdventureGameScreen({super.key});

  @override
  ConsumerState<AdventureGameScreen> createState() =>
      _AdventureGameScreenState();
}

class _AdventureGameScreenState extends ConsumerState<AdventureGameScreen> {
  final _confettiKey = GlobalKey<KidConfettiOverlayState>();

  void _onSessionChanged(AdventureSession? previous, AdventureSession next) {
    if (!next.isFinished || (previous?.isFinished ?? false)) return;
    _confettiKey.currentState?.burst();
    KidSoundService.instance
      ..playEffect(KidEffect.win)
      ..speak(
        next.stop == AdventurePath.stops.last
            ? KidVoiceLines.adventureAllDone
            : FeedbackVoiceBank.randomCelebration(),
      );
  }

  /// The step after [stop], or null at the end of the path.
  AdventureStop? _stopAfter(AdventureStop stop) =>
      stop.number < AdventurePath.stops.length
          ? AdventurePath.stops[stop.number]
          : null;

  String _hint(AppLocalizations l10n, AdventureActivity activity) =>
      switch (activity) {
        AdventureActivity.oddOneOut => l10n.adventureOddHint,
        AdventureActivity.pattern => l10n.adventurePatternHint,
        AdventureActivity.firstLetter => l10n.adventureLetterHint,
        AdventureActivity.whichHasMore => l10n.adventureMoreHint,
        AdventureActivity.memory => l10n.adventureMemoryHint,
      };

  Widget _buildBody(AppLocalizations l10n, AdventureSession session) {
    final sessionNotifier = ref.read(adventureSessionProvider.notifier);
    final stop = session.stop;
    final earnedStars = session.earnedStars;

    if (earnedStars != null) {
      final next = _stopAfter(stop);
      return AdventureResultView(
        animalId: stop.animalId,
        stars: earnedStars,
        onNext: next == null ? null : () => sessionNotifier.start(next),
        onPlayAgain: () => sessionNotifier.start(stop),
      );
    }

    final key = ValueKey(session.attempt);
    final hint = _hint(l10n, stop.activity);
    void celebrate() => _confettiKey.currentState?.smallBurst();

    return stop.activity == AdventureActivity.memory
        ? AdventureMemoryView(
            key: key,
            hint: hint,
            onRightAnswer: celebrate,
            onFinished: sessionNotifier.finish,
          )
        : AdventureQuizView(
            key: key,
            hint: hint,
            onRightAnswer: celebrate,
            onFinished: sessionNotifier.finish,
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(adventureSessionProvider);
    ref.listen(adventureSessionProvider, _onSessionChanged);

    return PopScope<Object?>(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) KidSoundService.instance.stop();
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
                      Align(
                        alignment: Alignment.centerLeft,
                        child: KidBackButton(
                          onTap: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(height: AppSizes.gapS),
                      Expanded(child: _buildBody(l10n, session)),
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
}
