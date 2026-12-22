import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_routes.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';
import 'package:zuvio_kids/core/utils/kid_voice_lines.dart';
import 'package:zuvio_kids/core/widgets/animated_kid_background.dart';
import 'package:zuvio_kids/core/widgets/kid_back_button.dart';
import 'package:zuvio_kids/core/widgets/kid_play_card.dart';
import 'package:zuvio_kids/features/alphabet/presentation/providers/alphabet_provider.dart';
import 'package:zuvio_kids/features/alphabet/presentation/widgets/session_card.dart';
import 'package:zuvio_kids/features/home/presentation/widgets/star_badge.dart';
import 'package:zuvio_kids/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/kid_guide_banner.dart';

/// Hub screen showing the 4 Alphabet Learning Sessions:
/// 1. Capital Letters (A–L)
/// 2. Capital Letters (M–Z)
/// 3. Small Letters (a–l)
/// 4. Small Letters (m–z)
/// Layer: Presentation Screen
class AlphabetHubScreen extends ConsumerWidget {
  const AlphabetHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final alphabetState = ref.watch(alphabetNotifierProvider).valueOrNull;
    final sessions = alphabetState?.sessions ?? [];
    final totalStars = alphabetState?.totalStars ?? 0;
    final notifier = ref.read(alphabetNotifierProvider.notifier);

    return Scaffold(
      body: AnimatedKidBackground(
        child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top Bar: Back Button + Title + Star Badge ─────────────────
              Row(
                children: [
                  KidBackButton(onTap: () => Navigator.pop(context)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      l10n.titleAlphabet,
                      style: AppTextStyles.headerTitle.copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  StarBadge(stars: totalStars),
                ],
              ),
              const SizedBox(height: 24),

              // ── Heading ───────────────────────────────────────────────────
              KidGuideBanner(
                friendAvatar: ref.watch(friendAvatarProvider),
                text: l10n.alphabetHubGuide,
                voice: KidVoiceLines.alphabetHub,
              ),
              const SizedBox(height: 16),

              // ── 4 Sessions List ───────────────────────────────────────────
              Expanded(
                child: sessions.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: sessions.length,
                        itemBuilder: (context, index) {
                          final session = sessions[index];
                          return KidPlayCard(
                        index: index,
                        isLocked: session.isLocked,
                        isCompleted: session.isCompleted,
                        child: SessionCard(
                              session: session,
                              onTap: () {
                                notifier.selectSession(session.id);
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.alphabetLearning,
                                );
                              },
                            ),
                      );
                        },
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
