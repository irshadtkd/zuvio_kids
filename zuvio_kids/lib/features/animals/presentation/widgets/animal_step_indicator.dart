import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/widgets/kid_progress_trail.dart';

/// Tappable trail of stars showing progress across the 10 animals in a session.
/// Layer: Presentation Widget
class AnimalStepIndicator extends StatelessWidget {
  const AnimalStepIndicator({
    super.key,
    required this.totalSteps,
    required this.currentIndex,
    required this.onStepTapped,
    this.activeColor = AppColors.navy,
  });

  final int totalSteps;
  final int currentIndex;
  final ValueChanged<int> onStepTapped;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return KidProgressTrail(
      total: totalSteps,
      currentIndex: currentIndex,
      activeColor: activeColor,
      onTapped: onStepTapped,
    );
  }
}
