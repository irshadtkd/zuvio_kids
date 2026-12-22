import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';

/// Chunky round back button used on every screen.
/// Layer: Core Widget
class KidBackButton extends StatelessWidget {
  const KidBackButton({super.key, required this.onTap});

  static const double _size = 52;

  final VoidCallback onTap;

  void _goBack() {
    // Whatever was being said belongs to the screen we are leaving
    KidSoundService.instance.stop();
    KidSoundService.instance.playEffect(KidEffect.pop);
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.themePalette;

    return Semantics(
      button: true,
      label: AppLocalizations.of(context)?.btnBack,
      child: KidBounce(
        child: GestureDetector(
          onTap: _goBack,
          child: Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: palette.primary, width: 3),
              boxShadow: [
                BoxShadow(
                  color: palette.primary.withValues(alpha: 0.45),
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              color: palette.primaryDark,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}
