import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/widgets/kid_buddy.dart';
import 'package:zuvio_kids/features/home/domain/entities/silly_surprise.dart';
import 'package:zuvio_kids/features/home/presentation/providers/silly_surprise_provider.dart';
import 'package:zuvio_kids/features/home/presentation/widgets/category_card.dart';

/// A [CategoryCard] whose monster can be silly. Tapping the card opens the
/// lesson, and tapping its giggling face starts a surprise.
/// Layer: Presentation Widget
class SillyCategoryCard extends ConsumerWidget {
  const SillyCategoryCard({
    super.key,
    required this.monster,
    required this.title,
    required this.backgroundColor,
    required this.buddyColor,
    required this.buddyStyle,
    required this.visual,
    required this.onTap,
    this.entranceDelayMs = 0,
  });

  final SillyMonster monster;
  final String title;
  final Color backgroundColor;
  final Color buddyColor;
  final KidBuddyStyle buddyStyle;
  final Widget visual;
  final VoidCallback onTap;
  final int entranceDelayMs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Only this card's own shows, so the other cards don't rebuild
    final show = ref.watch(
      sillySurpriseNotifierProvider
          .select((show) => show?.monster == monster ? show : null),
    );

    return CategoryCard(
      title: title,
      backgroundColor: backgroundColor,
      buddyColor: buddyColor,
      buddyStyle: buddyStyle,
      visual: visual,
      entranceDelayMs: entranceDelayMs,
      show: show,
      onSillyTap: () =>
          ref.read(sillySurpriseNotifierProvider.notifier).play(monster),
      onTap: () {
        ref.read(sillySurpriseNotifierProvider.notifier).stop();
        onTap();
      },
    );
  }
}
