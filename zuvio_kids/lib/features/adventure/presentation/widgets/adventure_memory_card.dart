import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';

/// Card that flips over to show an animal.
/// Layer: Presentation Widget
class AdventureMemoryCard extends StatelessWidget {
  const AdventureMemoryCard({
    super.key,
    required this.animalId,
    required this.size,
    required this.isFaceUp,
    required this.isFound,
    required this.onTap,
  });

  final String animalId;
  final double size;
  final bool isFaceUp;
  final bool isFound;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      // The animal stays a secret until the card is turned over
      label: isFaceUp ? animalId : '?',
      child: KidBounce(
        child: GestureDetector(
          onTap: onTap,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: isFaceUp ? 1 : 0),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
            builder: (context, turn, _) {
              final showsFront = turn >= 0.5;
              // The front is drawn half a turn further, so it isn't mirrored
              final angle = (showsFront ? turn - 1 : turn) * math.pi;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(angle),
                child: showsFront ? _front() : _back(context),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _front() => _face(
        color: AppColors.surface,
        edge: isFound ? AppColors.kidGreen : AppColors.border,
        child: SvgPicture.asset(
          '${CommonKeys.assetsAnimals}$animalId.svg',
          width: size * 0.78,
          height: size * 0.78,
        ),
      );

  Widget _back(BuildContext context) {
    final palette = context.themePalette;
    return _face(
      color: palette.primary,
      edge: palette.primaryDark,
      child: Icon(
        Icons.star_rounded,
        color: palette.highlight,
        size: size * 0.55,
      ),
    );
  }

  Widget _face({
    required Color color,
    required Color edge,
    required Widget child,
  }) =>
      Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size * 0.18),
          border: Border.all(color: edge, width: 4),
          boxShadow: [BoxShadow(color: edge, offset: const Offset(0, 4))],
        ),
        child: child,
      );
}
