import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/utils/kid_voice_lines.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_shake.dart';

/// One animal sticker. A won sticker plays the animal's sound and name when
/// tapped. A missing one is a grey shadow that shakes.
/// Layer: Presentation Widget
class StickerTile extends StatefulWidget {
  const StickerTile({super.key, required this.animalId, required this.isWon});

  final String animalId;
  final bool isWon;

  @override
  State<StickerTile> createState() => _StickerTileState();
}

class _StickerTileState extends State<StickerTile> {
  static const List<Color> _papers = [
    AppColors.cardYellow,
    AppColors.cardPink,
    AppColors.cardGreen,
    AppColors.cardLavender,
  ];

  int _missingTaps = 0;

  void _onTap() {
    if (widget.isWon) {
      KidSoundService.instance
          .playAnimalSoundThenName(widget.animalId, widget.animalId);
      return;
    }
    setState(() => _missingTaps++);
    KidSoundService.instance.playEffect(KidEffect.wrong);
    KidSoundService.instance.speak(KidVoiceLines.stickerMissing);
  }

  @override
  Widget build(BuildContext context) {
    final seed = widget.animalId.codeUnits.fold(0, (sum, unit) => sum + unit);

    return KidBounce(
      child: GestureDetector(
        onTap: _onTap,
        child: KidShake(
          trigger: _missingTaps,
          child: Transform.rotate(
            // Real stickers are never put on perfectly straight
            angle: widget.isWon ? (seed.isEven ? 0.05 : -0.05) : 0,
            child: AspectRatio(
              aspectRatio: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: widget.isWon
                      ? _papers[seed % _papers.length]
                      : AppColors.surface.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: AppColors.surface,
                    width: widget.isWon ? 6 : 3,
                  ),
                  boxShadow: [
                    if (widget.isWon)
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: SvgPicture.asset(
                    '${CommonKeys.assetsAnimals}${widget.animalId}.svg',
                    colorFilter: widget.isWon
                        ? null
                        : ColorFilter.mode(
                            AppColors.navy.withValues(alpha: 0.18),
                            BlendMode.srcIn,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
