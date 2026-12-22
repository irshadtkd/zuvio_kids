import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/widgets/kid_progress_trail.dart';

/// Trail of stars showing progress across the numbers in the active session.
/// Layer: Presentation Widget
class NumbersStepPills extends StatelessWidget {
  const NumbersStepPills({
    super.key,
    required this.totalItems,
    required this.currentIndex,
  });

  final int totalItems;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: KidProgressTrail(total: totalItems, currentIndex: currentIndex),
    );
  }
}
