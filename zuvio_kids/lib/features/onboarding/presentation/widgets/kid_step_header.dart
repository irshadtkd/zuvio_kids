import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/widgets/kid_back_button.dart';
import 'package:zuvio_kids/core/widgets/kid_progress_trail.dart';

/// Top bar with circular back button, title, and 3-step pill indicators.
class KidStepHeader extends StatelessWidget {
  const KidStepHeader({
    super.key,
    required this.title,
    required this.currentStep,
    this.totalSteps = 3,
    required this.onBack,
  });

  final String title;
  final int currentStep;
  final int totalSteps;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            // Circular white back button
            KidBackButton(onTap: onBack),
            const SizedBox(width: 16),
            // Title
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.headerTitle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Progress stars
        KidProgressTrail(total: totalSteps, currentIndex: currentStep),
      ],
    );
  }
}
