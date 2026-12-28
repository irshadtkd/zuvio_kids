import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_question.dart';

/// Draws any [AdventureItem], or a group of them, inside a square.
/// Layer: Presentation Widget
class AdventureItemVisual extends StatelessWidget {
  const AdventureItemVisual({super.key, required this.item, required this.size});

  final AdventureItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (item.count == 1) return _single(size);

    // Whole pixels, so rounding can never push a picture onto the next row
    final columns = math.sqrt(item.count).ceil();
    final cell = (size / columns).floorToDouble();
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: SizedBox(
          width: cell * columns,
          child: Wrap(
            alignment: WrapAlignment.center,
            children: [for (var i = 0; i < item.count; i++) _single(cell)],
          ),
        ),
      ),
    );
  }

  Widget _single(double dimension) => SizedBox.square(
        dimension: dimension,
        child: switch (item.kind) {
          AdventureItemKind.animal =>
            SvgPicture.asset('${CommonKeys.assetsAnimals}${item.id}.svg'),
          AdventureItemKind.letter => _Letter(letter: item.id),
          AdventureItemKind.ball => _Ball(color: _colorOf(item.id)),
        },
      );

  static Color _colorOf(String colorId) => switch (colorId) {
        'red' => AppColors.error,
        'yellow' => AppColors.candyYellow,
        'green' => AppColors.kidGreen,
        'blue' => AppColors.primary,
        _ => AppColors.spacePrimary,
      };
}

/// All letters share one color, so only their shape tells them apart.
class _Letter extends StatelessWidget {
  const _Letter({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      child: Text(
        letter,
        style: AppTextStyles.headerTitle.copyWith(
          fontSize: 96,
          height: 1.1,
          color: AppColors.primaryDark,
        ),
      ),
    );
  }
}

/// Shiny ball of a single color.
class _Ball extends StatelessWidget {
  const _Ball({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 0.86,
      heightFactor: 0.86,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.4, -0.45),
            radius: 0.9,
            colors: [Color.lerp(color, AppColors.surface, 0.45)!, color],
            stops: const [0, 0.55],
          ),
        ),
      ),
    );
  }
}
