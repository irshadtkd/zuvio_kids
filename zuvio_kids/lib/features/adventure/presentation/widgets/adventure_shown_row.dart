import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_question.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_item_visual.dart';

/// The pictures a round is about: one big animal, or a row that ends in a
/// question mark. The question mark turns into the answer once it is found.
/// Layer: Presentation Widget
class AdventureShownRow extends StatelessWidget {
  const AdventureShownRow({
    super.key,
    required this.items,
    required this.answer,
    required this.isAnswered,
  });

  static const double _itemSize = 64;
  static const double _singleSize = 170;

  final List<AdventureItem> items;
  final AdventureItem answer;
  final bool isAnswered;

  @override
  Widget build(BuildContext context) {
    if (items.length == 1) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: KidIdle(
          child: AdventureItemVisual(item: items.single, size: _singleSize),
        ),
      );
    }

    return Center(
      child: Container(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusXL),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, item) in items.indexed)
                Padding(
                  padding: const EdgeInsets.only(right: AppSizes.gapS),
                  child: KidPopIn(
                    index: index,
                    child: AdventureItemVisual(item: item, size: _itemSize),
                  ),
                ),
              if (isAnswered)
                KidPopIn(
                  key: const ValueKey('answer'),
                  child: AdventureItemVisual(item: answer, size: _itemSize),
                )
              else
                const KidIdle(
                  lift: 0,
                  grow: 0.12,
                  child: _QuestionMark(size: _itemSize),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionMark extends StatelessWidget {
  const _QuestionMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.themePalette;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.highlight,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(color: palette.highlightShadow, width: 3),
      ),
      child: Text('?', style: AppTextStyles.cardTitle),
    );
  }
}
