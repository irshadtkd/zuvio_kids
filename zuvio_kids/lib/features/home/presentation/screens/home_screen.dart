import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_routes.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/constants/app_strings.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/extensions/responsive_extension.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/providers/app_theme_provider.dart';
import 'package:zuvio_kids/core/providers/star_points_provider.dart';
import 'package:zuvio_kids/core/providers/streak_provider.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/theme/app_theme_mode.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/floating_mascot.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_buddy.dart';
import 'package:zuvio_kids/core/widgets/kid_fit_grid.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/core/widgets/level_badge.dart';
import 'package:zuvio_kids/core/widgets/streak_badge.dart';
import 'package:zuvio_kids/features/achievements/presentation/providers/achievements_provider.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_provider.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_banner.dart';
import 'package:zuvio_kids/features/alphabet/presentation/providers/alphabet_provider.dart';
import 'package:zuvio_kids/features/animals/presentation/providers/animals_provider.dart';
import 'package:zuvio_kids/features/colors/presentation/providers/colors_provider.dart';
import 'package:zuvio_kids/features/home/domain/entities/silly_surprise.dart';
import 'package:zuvio_kids/features/home/presentation/providers/silly_surprise_provider.dart';
import 'package:zuvio_kids/features/home/presentation/widgets/animated_background.dart';
import 'package:zuvio_kids/features/home/presentation/widgets/category_card.dart';
import 'package:zuvio_kids/features/home/presentation/widgets/silly_category_card.dart';
import 'package:zuvio_kids/features/home/presentation/widgets/star_badge.dart';
import 'package:zuvio_kids/features/home/presentation/widgets/theme_selection_dialog.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_provider.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/listen_play_banner.dart';
import 'package:zuvio_kids/features/numbers/presentation/providers/numbers_provider.dart';
import 'package:zuvio_kids/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/animal_avatar.dart';
import 'package:zuvio_kids/features/puzzle/presentation/providers/puzzle_provider.dart';
import 'package:zuvio_kids/features/shapes/presentation/providers/shapes_provider.dart';
import 'package:zuvio_kids/features/words/presentation/providers/words_provider.dart';

/// Home dashboard screen.
/// Tapping the avatar, name, or star badge opens a small bottom-sheet menu
/// with "Change Name", "Change Theme", and "Start Over".
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// Shows a compact bottom-sheet menu.
  Future<void> _showProfileMenu(BuildContext context, WidgetRef ref) async {
    ref.read(sillySurpriseNotifierProvider.notifier).stop();
    final l10n = AppLocalizations.of(context)!;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ProfileMenuSheet(
        onChangeName: () {
          Navigator.pop(ctx);
          _showChangeNameDialog(context, ref);
        },
        onChangeTheme: () {
          Navigator.pop(ctx);
          _showThemeSelectionDialog(context);
        },
        onLogout: () async {
          Navigator.pop(ctx);
          final isConfirmed = await _confirmStartOver(context);
          if (isConfirmed && context.mounted) await _logout(context, ref);
        },
        l10n: l10n,
      ),
    );
  }

  /// Displays the 3 child-friendly themes for selection.
  void _showThemeSelectionDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => Consumer(
        builder: (ctx, refConsumer, _) {
          final currentMode =
              refConsumer.watch(appThemeNotifierProvider).valueOrNull ??
                  AppThemeMode.sunnySky;
          return ThemeSelectionDialog(
            currentMode: currentMode,
            onThemeSelected: (selectedMode) {
              refConsumer
                  .read(appThemeNotifierProvider.notifier)
                  .setTheme(selectedMode);
            },
          );
        },
      ),
    );
  }

  /// Opens a dialog to change the child's name without wiping progress or stars.
  void _showChangeNameDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final currentName =
        ref.read(onboardingNotifierProvider).valueOrNull?.name ?? '';
    final controller = TextEditingController(text: currentName);

    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          l10n.menuChangeName,
          style: AppTextStyles.cardTitle.copyWith(
            fontSize: 22,
            color: AppColors.navy,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: AppSizes.nameMaxLength,
          decoration: InputDecoration(
            hintText: l10n.hintChildName,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(l10n.btnBack),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                ref.read(onboardingNotifierProvider.notifier).setName(newName);
                await ref
                    .read(onboardingNotifierProvider.notifier)
                    .completeOnboarding();
              }
              if (dialogCtx.mounted) {
                Navigator.pop(dialogCtx);
              }
            },
            child: Text(l10n.btnSaveProgress),
          ),
        ],
      ),
    );
  }

  /// Asks a grown-up before everything is erased. Closing the dialog in any
  /// other way counts as no.
  Future<bool> _confirmStartOver(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;

    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          l10n.startOverTitle,
          style: AppTextStyles.cardTitle.copyWith(
            fontSize: 22,
            color: AppColors.navy,
          ),
        ),
        content: Text(l10n.startOverMessage, style: AppTextStyles.speechBubbleBody),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: Text(l10n.btnErase),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(l10n.btnCancel),
          ),
        ],
      ),
    );
    return isConfirmed ?? false;
  }

  /// Clears stored star points and all local profile and module data on logout.
  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref.read(starPointsNotifierProvider.notifier).clearPoints();
    await ref.read(alphabetNotifierProvider.notifier).clearAllProgress();
    await ref.read(numbersNotifierProvider.notifier).clearAllProgress();
    await ref.read(colorsNotifierProvider.notifier).clearAllProgress();
    await ref.read(shapesNotifierProvider.notifier).clearAllProgress();
    await ref.read(puzzleNotifierProvider.notifier).clearAllProgress();
    await ref.read(animalsNotifierProvider.notifier).clearAllProgress();
    await ref.read(onboardingNotifierProvider.notifier).resetProfile();
    await ref.read(appThemeNotifierProvider.notifier).resetToDefault();
    await ref.read(streakNotifierProvider.notifier).clear();
    await ref.read(stickersNotifierProvider.notifier).clear();
    await ref.read(adventureProgressNotifierProvider.notifier).clear();
    await ref.read(wordProgressNotifierProvider.notifier).clear();
    await ref.read(achievementsNotifierProvider.notifier).clearAll();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.splash,
      (route) => false,
    );
  }

  /// Opens [route] after quieting any silly monster, so it doesn't talk over
  /// the next screen.
  void _open(BuildContext context, WidgetRef ref, String route) {
    ref.read(sillySurpriseNotifierProvider.notifier).stop();
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final themePalette = context.themePalette;
    final state = ref.watch(onboardingNotifierProvider).valueOrNull;
    final stars = ref.watch(starPointsNotifierProvider).valueOrNull ?? 0;
    final streak = ref.watch(streakNotifierProvider).valueOrNull ?? 0;
    final name =
        state?.name.isNotEmpty == true ? state!.name : AppStrings.defaultChildName;
    final avatar = state?.friendAvatar.isNotEmpty == true
        ? state!.friendAvatar
        : CommonKeys.defaultFriend;

    // Speak mascot greeting once on first build
    ref.listen(onboardingNotifierProvider, (previous, next) {
      if (previous?.valueOrNull == null && next.valueOrNull != null) {
        final childName = next.valueOrNull?.name ?? AppStrings.defaultChildName;
        KidSoundService.instance.speak(
          l10n.mascotGreetingHome(childName),
        );
      }
    });

    return Scaffold(
      backgroundColor: themePalette.scaffoldBackground,
      body: AnimatedKidBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  children: [
                    // ── Top Bar: Avatar + Greeting + Trophy + Star Badge ─────
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => _showProfileMenu(context, ref),
                          child: Container(
                            padding: const EdgeInsets.all(2.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFD13B), Color(0xFFFF6B6B)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFD13B).withValues(alpha: 0.35),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: AnimalAvatar(avatarType: avatar, size: 50),
                          ),
                        ),
                        const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _showProfileMenu(context, ref),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.homeGreeting(name),
                            style: AppTextStyles.homeGreeting,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.homePlayAndLearn,
                            style: AppTextStyles.homePlaySubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Trophy room access
                  KidBounce(
                    child: GestureDetector(
                      onTap: () => _open(context, ref, AppRoutes.trophyRoom),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: KidIdle(
                          turn: 0.15,
                          child: Text('🏆', style: TextStyle(fontSize: 24)),
                        ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StarBadge(
                    stars: stars,
                    onTap: () => _showProfileMenu(context, ref),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // ── Progress Row: Level Badge & Streak Badge ──────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LevelBadge(stars: stars),
                  if (streak > 0) StreakBadge(streak: streak),
                ],
              ),
              const SizedBox(height: 12),

              // ── Adventure Path + Listen & Play ────────────────────────
              _HomeBanners(
                adventure: AdventureBanner(
                  starsByStop:
                      ref.watch(adventureProgressNotifierProvider).valueOrNull ??
                          const {},
                  onTap: () => _open(context, ref, AppRoutes.adventure),
                ),
                listenAndPlay: ListenPlayBanner(
                  friendAvatar: avatar,
                  onTap: () {
                    ref.read(listeningNotifierProvider.notifier).start();
                    _open(context, ref, AppRoutes.listening);
                  },
                ),
              ),
              const SizedBox(height: 18),

              // ── Learning Category Grid ────────────────────────────
              Expanded(
                child: KidFitGrid(
                  columns: context.kidLayout(
                    phone: 2,
                    upright: 2,
                    sideways: 3,
                  ),
                  spacing: 16,
                  maxAspectHeight: 1.05,
                  minTileHeight: 100,
                  peeksWhenScrolling: true,
                  children: [
                    SillyCategoryCard(
                      monster: SillyMonster.alphabet,
                      title: l10n.categoryAlphabet,
                      backgroundColor: themePalette.cardAlphabet,
                      buddyColor: AppColors.numberCoral,
                      buddyStyle: KidBuddyStyle.roundEars,
                      visual: const AlphabetVisual(),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.alphabetHub),
                    ),
                    SillyCategoryCard(
                      monster: SillyMonster.numbers,
                      title: l10n.categoryNumbers,
                      backgroundColor: themePalette.cardNumbers,
                      entranceDelayMs: 90,
                      buddyColor: AppColors.primary,
                      buddyStyle: KidBuddyStyle.antennae,
                      visual: const NumbersVisual(),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.numbersHub),
                    ),
                    SillyCategoryCard(
                      monster: SillyMonster.shapes,
                      title: l10n.categoryShapes,
                      backgroundColor: themePalette.cardShapes,
                      entranceDelayMs: 180,
                      buddyColor: AppColors.kidGreen,
                      buddyStyle: KidBuddyStyle.horns,
                      visual: const ShapesVisual(),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.shapesHub),
                    ),
                    SillyCategoryCard(
                      monster: SillyMonster.colors,
                      title: l10n.categoryColors,
                      backgroundColor: themePalette.cardColors,
                      entranceDelayMs: 270,
                      buddyColor: AppColors.spacePrimary,
                      buddyStyle: KidBuddyStyle.hairTuft,
                      visual: const ColorsVisual(),
                      onTap: () {
                        ref.read(colorsNotifierProvider.notifier).playAgain();
                        Navigator.pushNamed(context, AppRoutes.colorsLearning);
                      },
                    ),
                    SillyCategoryCard(
                      monster: SillyMonster.animals,
                      title: l10n.categoryAnimals,
                      backgroundColor: themePalette.cardAnimals,
                      entranceDelayMs: 360,
                      buddyColor: AppColors.accent,
                      buddyStyle: KidBuddyStyle.pointyEars,
                      visual: const AnimalsVisual(),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.animalsHub),
                    ),
                    SillyCategoryCard(
                      monster: SillyMonster.puzzles,
                      title: l10n.categoryPuzzles,
                      backgroundColor: themePalette.cardPuzzles,
                      entranceDelayMs: 450,
                      buddyColor: AppColors.oceanPrimary,
                      buddyStyle: KidBuddyStyle.sprout,
                      visual: const PuzzlesVisual(),
                      onTap: () {
                        ref.read(puzzleNotifierProvider.notifier).generateNewSet();
                        Navigator.pushNamed(context, AppRoutes.puzzleSessions);
                      },
                    ),
                    SillyCategoryCard(
                      monster: SillyMonster.food,
                      title: l10n.categoryFood,
                      backgroundColor: themePalette.cardFood,
                      entranceDelayMs: 450,
                      buddyColor: AppColors.candyPrimary,
                      buddyStyle: KidBuddyStyle.chefHat,
                      visual: const EmojiVisual('🍎'),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.foodHub),
                    ),
                    SillyCategoryCard(
                      monster: SillyMonster.world,
                      title: l10n.categoryWorld,
                      backgroundColor: themePalette.cardWorld,
                      entranceDelayMs: 450,
                      buddyColor: AppColors.progressYellow,
                      buddyStyle: KidBuddyStyle.propellerCap,
                      visual: const EmojiVisual('🚗'),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.worldHub),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
          const Positioned(
            // Small and in the corner, so it doesn't cover a card's title
            right: 12,
            bottom: 4,
            child: FloatingMascot(size: 48),
          ),
        ],
      ),
    ),
  ),
);
  }
}

/// The two big play buttons: stacked, or side by side on wide screens.
class _HomeBanners extends StatelessWidget {
  const _HomeBanners({required this.adventure, required this.listenAndPlay});

  final Widget adventure;
  final Widget listenAndPlay;

  @override
  Widget build(BuildContext context) {
    final isWide = context.kidLayout(
      phone: false,
      upright: false,
      sideways: true,
    );
    if (isWide) {
      return Row(
        children: [
          Expanded(child: adventure),
          const SizedBox(width: AppSizes.gapM),
          Expanded(child: listenAndPlay),
        ],
      );
    }
    return Column(
      children: [
        adventure,
        const SizedBox(height: AppSizes.gapM),
        listenAndPlay,
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Profile bottom-sheet menu
// ─────────────────────────────────────────────────────────────────────────────

/// Rounded bottom sheet with "Change Name", "Change Theme", and "Start Over" menu items.
class _ProfileMenuSheet extends StatelessWidget {
  const _ProfileMenuSheet({
    required this.onChangeName,
    required this.onChangeTheme,
    required this.onLogout,
    required this.l10n,
  });

  final VoidCallback onChangeName;
  final VoidCallback onChangeTheme;
  final VoidCallback onLogout;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final themePalette = context.themePalette;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          const SizedBox(height: 12),
          const SizedBox(width: 40, height: 4, child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.all(Radius.circular(2)),
            ),
          )),
          const SizedBox(height: 16),

          // Change Name option
          _MenuTile(
            icon: Icons.edit_rounded,
            iconColor: AppColors.kidGreen,
            label: l10n.menuChangeName,
            onTap: onChangeName,
          ),

          const Divider(
            height: 1,
            color: AppColors.divider,
            indent: 20,
            endIndent: 20,
          ),

          // Change Theme option alongside Logout
          _MenuTile(
            icon: Icons.palette_rounded,
            iconColor: themePalette.primary,
            label: l10n.menuChangeTheme,
            onTap: onChangeTheme,
          ),

          const Divider(
            height: 1,
            color: AppColors.divider,
            indent: 20,
            endIndent: 20,
          ),

          // Logout option
          _MenuTile(
            icon: Icons.logout_rounded,
            iconColor: AppColors.error,
            label: l10n.menuLogout,
            labelColor: AppColors.error,
            onTap: onLogout,
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Single tappable row inside the profile menu sheet.
class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
    this.labelColor,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: AppTextStyles.speechBubbleBody.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: labelColor ?? AppColors.navy,
              ),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right_rounded, color: AppColors.divider, size: 22),
          ],
        ),
      ),
    );
  }
}
