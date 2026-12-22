import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_routes.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';

/// Round button that opens the sticker album.
/// Layer: Presentation Widget
class StickerAlbumButton extends StatelessWidget {
  const StickerAlbumButton({super.key});

  void _open(BuildContext context) {
    KidSoundService.instance.playEffect(KidEffect.pop);
    Navigator.pushNamed(context, AppRoutes.stickers);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)?.stickersTitle,
      child: KidBounce(
        child: GestureDetector(
          onTap: () => _open(context),
          child: Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: context.themePalette.highlight,
                width: 3,
              ),
            ),
            child: KidIdle(
              turn: 0.12,
              child: SvgPicture.asset('${CommonKeys.assetsAnimals}lion.svg'),
            ),
          ),
        ),
      ),
    );
  }
}
