import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/fitted_tiles.dart';
import 'package:zuvio_kids/core/widgets/kid_answer_reaction.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/features/words/domain/entities/word_item.dart';
import 'package:zuvio_kids/features/words/presentation/providers/word_lesson.dart';
import 'package:zuvio_kids/features/words/presentation/widgets/word_picture.dart';

/// Big pictures to choose from. After a wrong pick, the right one wiggles as a
/// hint.
/// Layer: Presentation Widget
class WordOptionsBoard extends StatelessWidget {
  const WordOptionsBoard({
    super.key,
    required this.lesson,
    required this.onPicked,
  });

  static const double _maxTileSize = 220;

  final WordLesson lesson;
  final ValueChanged<int> onPicked;

  @override
  Widget build(BuildContext context) {
    final question = lesson.question;
    final needsHint = !lesson.isAnswered && lesson.wrongPicks.isNotEmpty;

    return FittedTiles(
      count: question.options.length,
      maxTileSize: _maxTileSize,
      tileBuilder: (index, size) {
        final result = lesson.resultOf(index);
        return KidPopIn(
          index: index,
          child: KidAnswerReaction(
            result: result,
            child: KidIdle(
              enabled: needsHint && index == question.answerIndex,
              turn: 0.08,
              grow: 0.06,
              child: _OptionCard(
                word: question.options[index],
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
    required this.word,
    required this.size,
    required this.result,
    required this.onTap,
  });

  final WordItem word;
  final double size;
  final bool? result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final edge = result == true
        ? AppColors.kidGreen
        : context.themePalette.primary.withValues(alpha: 0.5);

    return Semantics(
      button: true,
      label: word.label,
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
              child: WordPicture(picture: word.picture, size: size * 0.7),
            ),
          ),
        ),
      ),
    );
  }
}
