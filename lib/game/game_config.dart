import 'dart:ui';

/// How the player locks into an empty 1x1 space on a moving conveyor column.
enum SlotFillMode {
  autoDwell,
  tapAction,
}

/// Signature 2D column palettes sampled directly from Kiki's striped dress &
/// the **KIKITRIS** emblem!
///
///Keeping existing enum identifiers so levels & tests stay clean:
/// - [cobaltBlue]: Deep Navy Collar Stripe (`#225EA8` -> `#0D3B75`)
/// - [emeraldTeal]: Petrol Cerulean Dress Stripe (`#1F7A9C` -> `#0F536E`)
/// - [electricViolet]: Rich Espresso Cocoa Dress Stripe (`#5C2E1E` -> `#36190F`)
/// - [magentaRose]: Vintage Terracotta Rust Dress Stripe (`#CF472E` -> `#9C2C1A`)
/// - [royalIndigo]: Halftone Sky Azure Emblem (`#3B9AD9` -> `#1C6CA6`)
enum TrackColorTheme {
  cobaltBlue,
  electricViolet,
  emeraldTeal,
  magentaRose,
  royalIndigo;

  Color get topColor {
    switch (this) {
      case TrackColorTheme.cobaltBlue:
        return const Color(0xFF225EA8);
      case TrackColorTheme.electricViolet:
        return const Color(0xFF6B3623);
      case TrackColorTheme.emeraldTeal:
        return const Color(0xFF2284A8);
      case TrackColorTheme.magentaRose:
        return const Color(0xFFD64B31);
      case TrackColorTheme.royalIndigo:
        return const Color(0xFF3B9AD9);
    }
  }

  Color get bottomColor {
    switch (this) {
      case TrackColorTheme.cobaltBlue:
        return const Color(0xFF0D3B75);
      case TrackColorTheme.electricViolet:
        return const Color(0xFF3B1B10);
      case TrackColorTheme.emeraldTeal:
        return const Color(0xFF0F5673);
      case TrackColorTheme.magentaRose:
        return const Color(0xFF9E2D19);
      case TrackColorTheme.royalIndigo:
        return const Color(0xFF1C6CA6);
    }
  }

  Color get lipColor {
    switch (this) {
      case TrackColorTheme.cobaltBlue:
        return const Color(0xFF072247);
      case TrackColorTheme.electricViolet:
        return const Color(0xFF210E08);
      case TrackColorTheme.emeraldTeal:
        return const Color(0xFF083447);
      case TrackColorTheme.magentaRose:
        return const Color(0xFF63180B);
      case TrackColorTheme.royalIndigo:
        return const Color(0xFF0F446E);
    }
  }
}

/// Central tuning & palette configuration for **KIKITRIS**.
class GameConfig {
  GameConfig._();

  // ---------------------------------------------------------------------------
  // 1. LOGICAL UNITS, CORRIDORS & HITBOX TOLERANCES
  // ---------------------------------------------------------------------------

  static const double unitSize = 1.0;
  static const double corridorWidthUnits = 1.0;
  static const double centerSafeWidthUnits = 1.6;

  static const double playerHitboxScale = 0.88;
  static const double playerHorizontalHitboxScale = 0.80;

  static const double minFakeGapSize = 0.70;
  static const double maxFakeGapSize = 0.85;
  static const double defaultFakeGapSize = 0.76;

  // ---------------------------------------------------------------------------
  // 2. LIVES & EXTRA LIFE PICKUP SQUARES
  // ---------------------------------------------------------------------------

  static const int startingLives = 3;
  static const int maxLives = 5;
  static const double respawnShieldSeconds = 1.1;

  static const double extraLifeSpawnMinSeconds = 7.5;
  static const double extraLifeSpawnMaxSeconds = 12.5;
  static const double extraLifeLifetimeSeconds = 9.5;

  // ---------------------------------------------------------------------------
  // 3. SPACE MATCHING, PASS-THROUGH & STRAIGHT-LINE FUSION TIMING
  // ---------------------------------------------------------------------------

  static const SlotFillMode slotFillMode = SlotFillMode.autoDwell;

  static const double innerColumnDwellSeconds = 0.26;
  static const double outerColumnDwellSeconds = 0.09;
  static const double slotCaptureToleranceX = 0.40;
  static const double gapEntryAssistToleranceY = 0.34;

  static const double linePreFuseShowSeconds = 0.30;
  static const double lockWallFlashSeconds = 0.42;
  static const double spawnFlashSeconds = 0.26;

  // ---------------------------------------------------------------------------
  // 4. PLAYER MOVEMENT & DUAL CONTROL PARAMETERS (SNAPPY & DYNAMIC!)
  // ---------------------------------------------------------------------------

  static const double stepHorizontalLerpSpeed = 28.0;
  static const double horizontalHoldSpeed = 9.2;
  static const double verticalHoldSpeed = 8.8;
  static const double verticalTapStepUnits = 0.95;
  static const double minSwipeDistancePx = 16.0;
  static const double relativeDragGain = 1.28;
  static const double arenaSideMarginUnits = 0.35;

  // ---------------------------------------------------------------------------
  // 5. KIKITRIS DRESS & EMBLEM PALETTE
  // ---------------------------------------------------------------------------

  /// Warm ivory-cream playfield & dress cream-stripe safe corridors!
  static const Color arenaBackground = Color(0xFFFBF6EC);
  static const Color corridorTint = Color(0xFFFFFDF9);
  static const Color gridLineColor = Color(0xFFE8DEC8);
  static const Color safeZoneTint = Color(0xFFFFF3DC);

  /// Emblem Navy & Dress Cobalt accents.
  static const Color trackBlockPrimary = Color(0xFF184B8C);
  static const Color trackBlockDeep = Color(0xFF0A264D);
  static const Color trackBlockCellBorder = Color(0xFFFFFDF9);

  /// KIKITRIS Golden-Tangerine Logo Lettering & Dress Ochre Stripe!
  static const Color playerOrange = Color(0xFFF5820D);
  static const Color filledSlotOrange = Color(0xFFEB7109);
  static const Color playerOrangeDark = Color(0xFFB84504);

  /// Extra Life square vibrant mint-teal accent.
  static const Color extraLifeGreenLight = Color(0xFF34D399);
  static const Color extraLifeGreen = Color(0xFF10B981);
  static const Color extraLifeGreenDark = Color(0xFF047857);

  /// Completed Straight-Line Pillar (Deep KIKITRIS Emblem Navy-Espresso).
  static const Color lockedWallFill = Color(0xFF0A1E3C);
  static const Color lockedWallAccent = Color(0xFF1A365D);
  static const Color dangerHighlight = Color(0xFFD93829);
}
