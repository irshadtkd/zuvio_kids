import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/animal_avatar.dart';

/// Wide button on Home that opens Listen & Play. The child's friend wears
/// headphones and nods along.
/// Layer: Presentation Widget
class ListenPlayBanner extends StatelessWidget {
  const ListenPlayBanner({
    super.key,
    required this.friendAvatar,
    required this.onTap,
  });

  static const double height = 84;
  static const double _friendSize = 58;

  final String friendAvatar;
  final VoidCallback onTap;

  void _onTap() {
    KidSoundService.instance.playEffect(KidEffect.pop);
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.themePalette;

    return Semantics(
      button: true,
      child: KidBounce(
        child: GestureDetector(
          onTap: _onTap,
          child: Container(
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [palette.primary, palette.primaryDark],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppColors.surface.withValues(alpha: 0.6),
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Color.lerp(palette.primaryDark, Colors.black, 0.3)!,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                KidIdle(
                  turn: 0.12,
                  child: CustomPaint(
                    foregroundPainter:
                        _HeadphonesPainter(color: palette.highlight),
                    child: AnimalAvatar(
                      avatarType: friendAvatar,
                      size: _friendSize,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.gapM),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.listenPlayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.buttonLabel.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.surface,
                        ),
                      ),
                      Text(
                        l10n.listenPlaySubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.homePlaySubtitle.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.gapS),
                KidIdle(
                  lift: 0,
                  turn: 0,
                  grow: 0.08,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: palette.highlight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: AppColors.navy,
                      size: 38,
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

/// Headphones that sit on a round animal face.
class _HeadphonesPainter extends CustomPainter {
  const _HeadphonesPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(s * 0.5, s * 0.52), radius: s * 0.46),
      math.pi * 1.08,
      math.pi * 0.84,
      false,
      Paint()
        ..color = AppColors.surface
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = s * 0.08,
    );

    for (final x in [0.04, 0.96]) {
      final cup = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(s * x, s * 0.58),
          width: s * 0.2,
          height: s * 0.36,
        ),
        Radius.circular(s * 0.1),
      );
      canvas
        ..drawRRect(cup, Paint()..color = color)
        ..drawRRect(
          cup,
          Paint()
            ..color = AppColors.surface
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.04,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _HeadphonesPainter oldDelegate) =>
      oldDelegate.color != color;
}
