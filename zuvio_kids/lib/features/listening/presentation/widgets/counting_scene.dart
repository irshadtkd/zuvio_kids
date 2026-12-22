import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/features/listening/data/datasources/listening_question_data.dart';
import 'package:zuvio_kids/features/listening/domain/entities/listening_question.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/fitted_tiles.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/listening_item_visual.dart';

/// Animals to count. Each tap gives the next animal its number and says it.
/// Layer: Presentation Widget
class CountingScene extends StatefulWidget {
  const CountingScene({super.key, required this.animalId, required this.count});

  final String animalId;
  final int count;

  @override
  State<CountingScene> createState() => _CountingSceneState();
}

class _CountingSceneState extends State<CountingScene> {
  /// Positions of the tapped animals, in the order they were counted.
  final List<int> _counted = [];

  void _onTap(int index) {
    if (_counted.contains(index)) return;
    setState(() => _counted.add(index));
    KidSoundService.instance.playEffect(KidEffect.pop);
    KidSoundService.instance
        .speak(ListeningQuestionData.numberWords[_counted.length]);
  }

  @override
  Widget build(BuildContext context) {
    return FittedTiles(
      count: widget.count,
      maxTileSize: 150,
      tileBuilder: (index, size) => KidPopIn(
        index: index,
        child: KidBounce(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _onTap(index),
            child: Stack(
              alignment: Alignment.center,
              children: [
                ListeningItemVisual(
                  item: ListeningItem(
                    kind: ListeningItemKind.animal,
                    id: widget.animalId,
                    spokenName: widget.animalId,
                  ),
                  size: size,
                ),
                if (_counted.contains(index))
                  Positioned(
                    top: 0,
                    right: 0,
                    child: KidPopIn(
                      child: _NumberBadge(
                        number: _counted.indexOf(index) + 1,
                        size: size * 0.42,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number, required this.size});

  final int number;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(
        color: AppColors.numberCoral,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surface, width: 3),
      ),
      child: FittedBox(
        child: Text(
          '$number',
          style: AppTextStyles.buttonLabel.copyWith(
            color: AppColors.surface,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
