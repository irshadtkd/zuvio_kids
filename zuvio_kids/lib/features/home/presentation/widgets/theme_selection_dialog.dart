import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_mode.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_scene_painter.dart';

/// Interactive modal dialog allowing kids to choose between the UI themes.
/// Layer: Presentation Widget
class ThemeSelectionDialog extends StatelessWidget {
  const ThemeSelectionDialog({
    super.key,
    required this.currentMode,
    required this.onThemeSelected,
  });

  final AppThemeMode currentMode;
  final ValueChanged<AppThemeMode> onThemeSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentPalette = context.themePalette;
    final options = [
      (
        mode: AppThemeMode.sunnySky,
        title: l10n.themeSunnySky,
        description: l10n.themeSunnySkyDesc,
      ),
      (
        mode: AppThemeMode.candyCarnival,
        title: l10n.themeCandyCarnival,
        description: l10n.themeCandyCarnivalDesc,
      ),
      (
        mode: AppThemeMode.magicMeadow,
        title: l10n.themeMagicMeadow,
        description: l10n.themeMagicMeadowDesc,
      ),
      (
        mode: AppThemeMode.oceanSplash,
        title: l10n.themeOceanSplash,
        description: l10n.themeOceanSplashDesc,
      ),
      (
        mode: AppThemeMode.starrySpace,
        title: l10n.themeStarrySpace,
        description: l10n.themeStarrySpaceDesc,
      ),
    ];

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Row: Title + Close Icon
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: currentPalette.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.palette_rounded,
                    color: currentPalette.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.themeDialogTitle,
                        style: AppTextStyles.cardTitle.copyWith(
                          fontSize: 22,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        l10n.themeDialogSubtitle,
                        style: AppTextStyles.cardSubtitle.copyWith(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                    size: 26,
                  ),
                  tooltip: l10n.btnClose,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Theme Option Cards
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final option in options)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: KidBounce(
                          child: _ThemeOptionCard(
                            mode: option.mode,
                            title: option.title,
                            description: option.description,
                            isSelected: currentMode == option.mode,
                            onTap: () => onThemeSelected(option.mode),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Done Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: currentPalette.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusL),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  l10n.btnClose,
                  style: AppTextStyles.buttonLabel.copyWith(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Single card representing one theme option in the selection dialog.
class _ThemeOptionCard extends StatelessWidget {
  const _ThemeOptionCard({
    required this.mode,
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  final AppThemeMode mode;
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppThemePalette.fromMode(mode);
    final activeColor = palette.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.08)
              : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : AppColors.border,
            width: isSelected ? 2.5 : 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.16),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            // Tiny picture of the theme
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ColoredBox(
                color: palette.scaffoldBackground,
                child: CustomPaint(
                  size: const Size.square(64),
                  painter: KidScenePainter(
                    mode: mode,
                    animation: const AlwaysStoppedAnimation(0.27),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Theme Name & Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.cardTitle.copyWith(
                      fontSize: 18,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: AppTextStyles.cardSubtitle.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Selection Checkmark / Radio Badge
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isSelected ? activeColor : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? activeColor : AppColors.divider,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 20,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
