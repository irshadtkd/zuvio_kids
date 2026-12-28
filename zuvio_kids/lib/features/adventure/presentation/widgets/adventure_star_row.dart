import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';

/// Three stars, with the first [earned] ones lit up.
/// Layer: Presentation Widget
class AdventureStarRow extends StatelessWidget {
  const AdventureStarRow({super.key, required this.earned, required this.size});

  static const int total = 3;

  final int earned;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++)
          Icon(
            Icons.star_rounded,
            size: size,
            color: i < earned ? AppColors.starYellow : AppColors.cardLocked,
          ),
      ],
    );
  }
}
