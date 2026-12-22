import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/features/colors/data/datasources/color_data.dart';
import 'package:zuvio_kids/features/listening/domain/entities/listening_question.dart';
import 'package:zuvio_kids/features/shapes/presentation/widgets/shape_visual.dart';

/// Draws any [ListeningItem]: an animal, letter, number, color or shape.
/// Layer: Presentation Widget
class ListeningItemVisual extends StatelessWidget {
  const ListeningItemVisual({super.key, required this.item, required this.size});

  static const List<Color> _inks = [
    AppColors.numberCoral,
    AppColors.primary,
    AppColors.kidGreen,
    AppColors.spacePrimary,
  ];

  final ListeningItem item;
  final double size;

  /// Always the same for the same item, so it never changes mid-game.
  Color get _ink {
    final sum = item.id.codeUnits.fold(0, (total, unit) => total + unit);
    return _inks[sum % _inks.length];
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: switch (item.kind) {
        ListeningItemKind.animal => SvgPicture.asset(
            '${CommonKeys.assetsAnimals}${item.id}.svg',
          ),
        ListeningItemKind.letter || ListeningItemKind.number => FittedBox(
            child: Text(
              item.id,
              style: AppTextStyles.headerTitle.copyWith(
                fontSize: 96,
                height: 1.1,
                fontWeight: FontWeight.w900,
                color: _ink,
              ),
            ),
          ),
        ListeningItemKind.color => _ColorBall(color: _colorOf(item.id)),
        ListeningItemKind.shape => ShapeVisualWidget(
            shapeId: item.id,
            size: size,
            color: _ink,
          ),
      },
    );
  }

  static Color _colorOf(String id) => Color(
        switch (id) {
          'red' => ColorData.hexRed,
          'yellow' => ColorData.hexYellow,
          'green' => ColorData.hexGreen,
          'blue' => ColorData.hexBlue,
          'orange' => ColorData.hexOrange,
          'purple' => ColorData.hexPurple,
          _ => ColorData.hexPink,
        },
      );
}

/// Shiny ball of a single color.
class _ColorBall extends StatelessWidget {
  const _ColorBall({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.4, -0.45),
          radius: 0.9,
          colors: [Color.lerp(color, Colors.white, 0.45)!, color],
          stops: const [0, 0.55],
        ),
      ),
    );
  }
}
