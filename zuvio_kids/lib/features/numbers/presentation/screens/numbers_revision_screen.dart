import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_routes.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/animated_kid_background.dart';
import 'package:zuvio_kids/core/widgets/kid_button.dart';
import 'package:zuvio_kids/core/widgets/reset_button.dart';
import 'package:zuvio_kids/features/numbers/presentation/providers/numbers_provider.dart';
import 'package:zuvio_kids/features/numbers/presentation/widgets/number_revision_board.dart';
import 'package:zuvio_kids/features/numbers/presentation/widgets/numbers_top_bar.dart';

/// Shows all numbers of a completed session together so the child can count
/// and revise them.
/// - Straight after a session, it leads on to the congratulations screen.
/// - Opened from the hub, it returns to the hub.
/// Layer: Presentation Screen
class NumbersRevisionScreen extends ConsumerStatefulWidget {
  const NumbersRevisionScreen({super.key});

  @override
  ConsumerState<NumbersRevisionScreen> createState() =>
      _NumbersRevisionScreenState();
}

class _NumbersRevisionScreenState extends ConsumerState<NumbersRevisionScreen> {
  void _onFinish() {
    final isAfterSession =
        ref.read(numbersNotifierProvider).valueOrNull?.isSessionCompleted ??
            false;

    if (isAfterSession) {
      Navigator.pushReplacementNamed(context, AppRoutes.numbersCongrats);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(numbersNotifierProvider).valueOrNull;
    final session = state?.activeSession;

    if (state == null || session == null) {
      return Scaffold(
        backgroundColor: context.themePalette.scaffoldBackground,
        body: Center(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.btnBack),
          ),
        ),
      );
    }

    final notifier = ref.read(numbersNotifierProvider.notifier);

    return PopScope<Object?>(
      // After a session, going back must still reach the celebration screen.
      canPop: !state.isSessionCompleted,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          KidSoundService.instance.stop();
        } else {
          _onFinish();
        }
      },
      child: Scaffold(
        backgroundColor: context.themePalette.scaffoldBackground,
        body: AnimatedKidBackground(
          child: SafeArea(
            child: Column(
              children: [
                NumbersTopBar(
                  title: l10n.titleNumbersRevision,
                  isMuted: KidSoundService.instance.isMuted,
                  onToggleMute: () {
                    setState(KidSoundService.instance.toggleMute);
                  },
                  onBack: _onFinish,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingL,
                    vertical: AppSizes.paddingS,
                  ),
                  child: Text(
                    state.isRevisionComplete
                        ? l10n.successNumbersRevision
                        : l10n.instructionNumbersRevision,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.cardSubtitle,
                  ),
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSizes.maxContentWidth,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.paddingM,
                        ),
                        child: NumberRevisionBoard(
                          numbers: session.numbers,
                          countedCount: state.revisedCount,
                          onNumberTapped: (index) {
                            KidSoundService.instance
                                .speak(session.numbers[index].wordName);
                            notifier.onRevisionNumberTapped(index);
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingL),
                  child: Row(
                    children: [
                      ResetButton(
                        tooltip: l10n.tooltipCountAgain,
                        onPressed:
                            state.revisedCount > 0 ? notifier.resetRevision : null,
                      ),
                      const SizedBox(width: AppSizes.gapM),
                      Expanded(
                        child: KidButton(
                          label: state.isSessionCompleted
                              ? l10n.btnNext
                              : l10n.btnDone,
                          showArrow: state.isSessionCompleted,
                          onPressed: _onFinish,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
