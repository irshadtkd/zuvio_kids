import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/features/home/domain/entities/silly_surprise.dart';

/// What a monster shows on its tummy during a surprise.
/// Layer: Presentation Widget
class SillyPicture extends StatelessWidget {
  const SillyPicture({
    super.key,
    required this.surprise,
    required this.isRevealed,
  });

  static const double _animalSize = 48;

  final SillySurprise surprise;

  /// False hides the answer to a riddle behind a question mark.
  final bool isRevealed;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.cardTitle.copyWith(
      height: 1.1,
      color: AppColors.primaryDark,
    );
    if (!isRevealed) return Text('?', style: style);

    final animalId = surprise.animalId;
    if (animalId != null) {
      return SvgPicture.asset(
        '${CommonKeys.assetsAnimals}$animalId.svg',
        width: _animalSize,
        height: _animalSize,
      );
    }

    final symbol = surprise.symbol;
    final emoji = surprise.emoji;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (symbol != null) Text(symbol, style: style),
        if (emoji != null)
          Text(emoji, style: const TextStyle(fontSize: 28, height: 1.2)),
      ],
    );
  }
}
