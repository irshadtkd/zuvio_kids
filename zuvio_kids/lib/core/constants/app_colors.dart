import 'package:flutter/material.dart';

/// Centralised colour palette for ZuvioKids.
/// Never use raw [Color] literals in widgets — always reference this class.
abstract final class AppColors {
  // ── Primary brand ────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF4A90D9);
  static const Color primaryDark = Color(0xFF2C6FAC);
  static const Color primaryLight = Color(0xFF79B8F4);

  // ── Accent ───────────────────────────────────────────────────────────────
  static const Color accent = Color(0xFFFF8C42);
  static const Color accentLight = Color(0xFFFFB380);

  // ── Background ───────────────────────────────────────────────────────────
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFECF2FB);

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFFB0B8C4);

  // ── Semantic ─────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF34C759);
  static const Color error = Color(0xFFFF3B30);
  static const Color warning = Color(0xFFFF9500);
  static const Color info = Color(0xFF5AC8FA);

  // ── Divider / Border ─────────────────────────────────────────────────────
  static const Color divider = Color(0xFFE5E9F0);
  static const Color border = Color(0xFFD1D9E6);

  // ── Kid Theme Specific (Screenshots) ─────────────────────────────────────
  static const Color appSkyBlue = Color(0xFFBCE4FD);
  static const Color navy = Color(0xFF19253C);
  static const Color kidGreen = Color(0xFF33B763);
  static const Color kidGreenShadow = Color(0xFF24944F);
  static const Color progressYellow = Color(0xFFFFB800);

  // ── Class & Friend Cards ──────────────────────────────────────────────────
  static const Color cardYellow = Color(0xFFFFC83A);
  static const Color cardPink = Color(0xFFFF9595);
  static const Color cardGreen = Color(0xFFA1E4B8);
  static const Color cardPeach = Color(0xFFFED089);
  static const Color cardCat = Color(0xFFFFC5B2);
  static const Color cardPurple = Color(0xFFE5D4F6);
  static const Color cardLavender = Color(0xFFD0C3FA);
  static const Color cardBlue = Color(0xFF8CD4F7);
  static const Color gardenTrackGreen = Color(0xFFE2F6EA);
  static const Color starYellow = Color(0xFFFFB800);
  static const Color speechBubbleBg = Color(0xFFFFFFFF);
  static const Color cardLocked = Color(0xFFE2EAF2);
  static const Color numberCoral = Color(0xFFFF6262);

  // ── Candy Carnival Theme ──────────────────────────────────────────────────
  static const Color candyPinkBg = Color(0xFFFFD9E8);
  static const Color candyPrimary = Color(0xFFFF5286);
  static const Color candyPrimaryDark = Color(0xFFD82862);
  static const Color candyButton = Color(0xFFFF5286);
  static const Color candyButtonShadow = Color(0xFFD92B6B);
  static const Color candyDark = Color(0xFF2B1630);
  static const Color candyYellow = Color(0xFFFFD447);
  static const Color candyCardYellow = Color(0xFFFFD447);
  static const Color candyCardPink = Color(0xFFFF87B2);
  static const Color candyCardGreen = Color(0xFF8BE2CB);
  static const Color candyCardPurple = Color(0xFFD2A3FF);
  static const Color candyCardPeach = Color(0xFFFFB593);
  static const Color candyCardBlue = Color(0xFF8CE1FA);

  // ── Magic Meadow Theme ────────────────────────────────────────────────────
  static const Color meadowGreenBg = Color(0xFFD0F4DD);
  static const Color meadowPrimary = Color(0xFF1CB76E);
  static const Color meadowPrimaryDark = Color(0xFF128D52);
  static const Color meadowButton = Color(0xFF1EB972);
  static const Color meadowButtonShadow = Color(0xFF128D52);
  static const Color meadowDark = Color(0xFF12281D);
  static const Color meadowYellow = Color(0xFFFFC83A);
  static const Color meadowCardYellow = Color(0xFFFFD447);
  static const Color meadowCardCoral = Color(0xFFFF8E8E);
  static const Color meadowCardGreen = Color(0xFF78E09A);
  static const Color meadowCardViolet = Color(0xFFCCB0FF);
  static const Color meadowCardOrange = Color(0xFFFFAA47);
  static const Color meadowCardSky = Color(0xFF7CD7F7);

  // ── Ocean Splash Theme ────────────────────────────────────────────────────
  static const Color oceanBg = Color(0xFFA8E6F2);
  static const Color oceanPrimary = Color(0xFF0E94B8);
  static const Color oceanPrimaryDark = Color(0xFF0A6E8A);
  static const Color oceanButton = Color(0xFFFF8A5C);
  static const Color oceanButtonShadow = Color(0xFFD9653A);
  static const Color oceanDark = Color(0xFF0D2F3D);
  static const Color oceanCardTeal = Color(0xFF7FE0D0);
  static const Color oceanCardBlue = Color(0xFF8CCBFF);

  // ── Starry Space Theme ────────────────────────────────────────────────────
  static const Color spaceBg = Color(0xFFC9BEFF);
  static const Color spacePrimary = Color(0xFF6C4CE0);
  static const Color spacePrimaryDark = Color(0xFF4E33B5);
  static const Color spaceButton = Color(0xFFFF7EB6);
  static const Color spaceButtonShadow = Color(0xFFD6558F);
  static const Color spaceDark = Color(0xFF221A45);
  static const Color spaceCardMint = Color(0xFF9BF0D8);

  // ── Background Scenery ────────────────────────────────────────────────────
  static const Color sceneSun = Color(0xFFFFD54F);
  static const Color sceneSunLight = Color(0xFFFFE68A);
  static const Color sceneGrass = Color(0xFF86D67F);
  static const Color sceneGrassLight = Color(0xFFB0E8A0);
  static const Color sceneStem = Color(0xFF4FAE5A);
  static const Color sceneWood = Color(0xFFB07A4A);
  static const Color sceneIcing = Color(0xFFFFA9CB);
  static const Color sceneIcingLight = Color(0xFFFFC7DD);
  static const Color sceneSand = Color(0xFFFFE3A6);
  static const Color sceneSeaweed = Color(0xFF3DBB8F);
  static const Color sceneSeaweedLight = Color(0xFF79D9A8);
  static const Color sceneMoon = Color(0xFFE9E4FF);
  static const Color sceneCrater = Color(0xFFCFC5F5);
}
