import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/kid_talking.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/animal_avatar.dart';

/// The child's own friend, which moves while the voice talks, next to a speech
/// bubble with [text].
/// Layer: Presentation Widget
class KidFriendBubble extends StatelessWidget {
  const KidFriendBubble({
    super.key,
    required this.friendAvatar,
    required this.text,
  });

  final String friendAvatar;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.themePalette;

    return Row(
      children: [
        KidTalking(
          child: AnimalAvatar(avatarType: friendAvatar, size: 68),
        ),
        const SizedBox(width: AppSizes.gapM),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingM,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: AppColors.speechBubbleBg,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppSizes.radiusXL),
                topRight: Radius.circular(AppSizes.radiusXL),
                bottomRight: Radius.circular(AppSizes.radiusXL),
                bottomLeft: Radius.circular(AppSizes.radiusS),
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.primary.withValues(alpha: 0.25),
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: AppTextStyles.speechBubbleBody.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.gapS),
                Icon(Icons.volume_up_rounded, color: palette.primary, size: 26),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
