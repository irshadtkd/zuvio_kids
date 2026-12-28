import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/fitted_tiles.dart';
import 'package:zuvio_kids/core/widgets/kid_answer_reaction.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_question.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_quiz_notifier.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_item_visual.dart';

/// Big picture cards to choose from. After two wrong picks, the right card
/// wiggles as a hint.
/// Layer: Presentation Widget
class AdventureOptionsBoard extends StatelessWidget {
  const AdventureOptionsBoard({
    super.key,
    required this.state,
    required this.onPicked,
  });

  static const double _maxTileSize = 220;
  static const int _picksBeforeHint = 2;

  final AdventureQuizState state;
  final ValueChanged<int> onPicked;

  /// With only two or three cards, one mistake is enough for a hint.
  bool get _needsHint {
    if (state.isAnswered || state.wrongPicks.isEmpty) return false;
    return state.question.options.length <= 3 ||
        state.wrongPicks.length >= _picksBeforeHint;
  }

  @override
  Widget build(BuildContext context) {
    final question = state.question;

    return FittedTiles(
      count: question.options.length,
      maxTileSize: _maxTileSize,
      tileBuilder: (index, size) {
        final result = state.resultOf(index);
        return KidPopIn(
          index: index,
          child: KidAnswerReaction(
            result: result,
            child: KidIdle(
              enabled: _needsHint && index == question.answerIndex,
              turn: 0.08,
              grow: 0.06,
              child: _OptionCard(
                item: question.options[index],
                size: size,
                result: result,
                onTap: () => onPicked(index),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.item,
    required this.size,
    required this.result,
    required this.onTap,
  });

  final AdventureItem item;
  final double size;
  final bool? result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final edge = result == true
        ? AppColors.kidGreen
        : context.themePalette.primary.withValues(alpha: 0.5);
    final name = item.count == 1
        ? item.spokenName
        : '${item.count} ${item.spokenName}';

    return Semantics(
      button: true,
      label: name,
      child: KidBounce(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedOpacity(
            opacity: result == false ? 0.5 : 1,
            duration: const Duration(milliseconds: 300),
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(size * 0.18),
                border: Border.all(
                  color: edge,
                  width: result == true ? 6 : AppSizes.gapXS,
                ),
                boxShadow: [
                  BoxShadow(color: edge, offset: const Offset(0, 6)),
                ],
              ),
              child: AdventureItemVisual(item: item, size: size * 0.76),
            ),
          ),
        ),
      ),
    );
  }
}
