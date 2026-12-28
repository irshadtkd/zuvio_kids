import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/core/widgets/kid_silly_dance.dart';
import 'package:zuvio_kids/features/words/domain/entities/word_item.dart';
import 'package:zuvio_kids/features/words/presentation/widgets/word_picture.dart';

/// A word with a big picture. It introduces itself when it appears, and dances
/// and says it again when it is tapped.
/// Layer: Presentation Widget
class WordCard extends StatefulWidget {
  const WordCard({super.key, required this.word, required this.moveIndex});

  static const double _maxSize = 380;

  final WordItem word;

  /// Picks the dance, so neighbouring words move differently.
  final int moveIndex;

  @override
  State<WordCard> createState() => _WordCardState();
}

class _WordCardState extends State<WordCard> {
  int _taps = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _speak();
    });
  }

  void _speak() => KidSoundService.instance.speak(widget.word.line);

  void _onTap() {
    setState(() => _taps++);
    KidSoundService.instance.playEffect(KidEffect.pop);
    _speak();
  }

  @override
  Widget build(BuildContext context) {
    final edge = context.themePalette.primary.withValues(alpha: 0.5);
    const moves = KidDanceMove.values;

    return Semantics(
      button: true,
      label: widget.word.label,
      onTap: _onTap,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size =
              math.min(WordCard._maxSize, constraints.biggest.shortestSide);

          return Center(
            child: KidBounce(
              child: GestureDetector(
                onTap: _onTap,
                child: Container(
                  width: size,
                  height: size,
                  padding: const EdgeInsets.all(AppSizes.paddingM),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(size * 0.14),
                    border: Border.all(color: edge, width: AppSizes.gapXS),
                    boxShadow: [
                      BoxShadow(color: edge, offset: const Offset(0, 8)),
                    ],
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: KidIdle(
                            child: KidSillyDance(
                              trigger: _taps == 0 ? null : _taps,
                              move: moves[widget.moveIndex % moves.length],
                              child: WordPicture(
                                picture: widget.word.picture,
                                size: size * 0.55,
                              ),
                            ),
                          ),
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.word.label,
                          style: AppTextStyles.cardTitle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
