import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/widgets/kid_star_row.dart';

/// Big card that opens a word topic: pictures, a title, and the stars won.
/// Layer: Presentation Widget
class WordTopicCard extends StatelessWidget {
  const WordTopicCard({
    super.key,
    required this.title,
    required this.pictures,
    required this.stars,
    required this.color,
    required this.onTap,
  });

  /// Room below the card for its solid edge.
  static const double _edge = 6;

  final String title;
  final String pictures;
  final int stars;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(bottom: _edge),
          child: Container(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppSizes.radiusXL),
              border: Border.all(color: AppColors.surface, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Color.lerp(color, Colors.black, 0.28)!,
                  offset: const Offset(0, _edge),
                ),
              ],
            ),
            child: FittedBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    pictures,
                    style: AppTextStyles.base.copyWith(fontSize: 52),
                  ),
                  Text(
                    title,
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 26),
                  ),
                  KidStarRow(earned: stars, size: AppSizes.iconL),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
