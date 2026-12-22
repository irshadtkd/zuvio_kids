import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/kid_answer_reaction.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/features/listening/domain/entities/listening_question.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_state.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/fitted_tiles.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/listening_item_visual.dart';

/// Big picture cards to choose from. After a wrong pick, the right card
/// wiggles as a hint.
/// Layer: Presentation Widget
class ListeningOptionsBoard extends StatelessWidget {
  const ListeningOptionsBoard({
    super.key,
    required this.state,
    required this.onPicked,
    this.maxTileSize = 240,
  });

  final ListeningState state;
  final ValueChanged<ListeningItem> onPicked;
  final double maxTileSize;

  /// True for the right pick, false for a wrong one, null if not picked.
  bool? _resultOf(ListeningItem item) {
    if (state.wrongPicks.contains(item)) return false;
    return state.isAnswered && item == state.question.answer ? true : null;
  }

  @override
  Widget build(BuildContext context) {
    final options = state.question.options;

    return FittedTiles(
      count: options.length,
      maxTileSize: maxTileSize,
      tileBuilder: (index, size) {
        final item = options[index];
        final needsHint = state.wrongPicks.isNotEmpty &&
            !state.isAnswered &&
            item == state.question.answer;

        return KidPopIn(
          index: index,
          child: KidAnswerReaction(
            result: _resultOf(item),
            child: KidIdle(
              enabled: needsHint,
              turn: 0.08,
              grow: 0.06,
              child: _OptionCard(
                item: item,
                size: size,
                result: _resultOf(item),
                onTap: () => onPicked(item),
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

  final ListeningItem item;
  final double size;
  final bool? result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Animal pictures have empty space around them, so they can be larger
    final share = item.kind == ListeningItemKind.animal ? 0.9 : 0.7;
    final edge = result == true
        ? AppColors.kidGreen
        : context.themePalette.primary.withValues(alpha: 0.5);

    return Semantics(
      button: true,
      label: item.spokenName,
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
              child: ListeningItemVisual(item: item, size: size * share),
            ),
          ),
        ),
      ),
    );
  }
}
