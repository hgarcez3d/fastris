import 'dart:ui';

/// How the player locks into an empty 1x1 space on a moving conveyor column.
enum SlotFillMode {
  autoDwell,
  tapAction,
}

/// Splashy 2D color palettes for individual conveyor columns!
enum TrackColorTheme {
  cobaltBlue,
  electricViolet,
  emeraldTeal,
  magentaRose,
  royalIndigo;

  Color get topColor {
    switch (this) {
      case TrackColorTheme.cobaltBlue:
        return const Color(0xFF29B6F6);
      case TrackColorTheme.electricViolet:
        return const Color(0xFFAB47BC);
      case TrackColorTheme.emeraldTeal:
        return const Color(0xFF26A69A);
      case TrackColorTheme.magentaRose:
        return const Color(0xFFEC407A);
      case TrackColorTheme.royalIndigo:
        return const Color(0xFF5C6BC0);
    }
  }

  Color get bottomColor {
    switch (this) {
      case TrackColorTheme.cobaltBlue:
        return const Color(0xFF0277BD);
      case TrackColorTheme.electricViolet:
        return const Color(0xFF6A1B9A);
      case TrackColorTheme.emeraldTeal:
        return const Color(0xFF00796B);
      case TrackColorTheme.magentaRose:
        return const Color(0xFFAD1457);
      case TrackColorTheme.royalIndigo:
        return const Color(0xFF283593);
    }
  }

  Color get lipColor {
    switch (this) {
      case TrackColorTheme.cobaltBlue:
        return const Color(0xFF01436B);
      case TrackColorTheme.electricViolet:
        return const Color(0xFF38006B);
      case TrackColorTheme.emeraldTeal:
        return const Color(0xFF004D40);
      case TrackColorTheme.magentaRose:
        return const Color(0xFF6A0036);
      case TrackColorTheme.royalIndigo:
        return const Color(0xFF1A237E);
    }
  }
}

/// Central tuning configuration for **Fastris**.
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

  /// Lives granted at the start of each level.
  static const int startingLives = 3;

  /// Maximum lives cap when collecting green Extra Life squares.
  static const int maxLives = 5;

  /// Brief post-crash spawn invincibility shield duration (in seconds).
  static const double respawnShieldSeconds = 1.1;

  /// Interval window (in seconds) between Extra Life square spawns.
  static const double extraLifeSpawnMinSeconds = 7.5;
  static const double extraLifeSpawnMaxSeconds = 12.5;

  /// How long an Extra Life square stays on the board before fading away.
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
  // 5. CORE VISUAL PALETTE
  // ---------------------------------------------------------------------------

  static const Color arenaBackground = Color(0xFFF8FAFC);
  static const Color corridorTint = Color(0xFFFFFFFF);
  static const Color gridLineColor = Color(0xFFE2E8F0);
  static const Color safeZoneTint = Color(0xFFFFF8EE);

  static const Color trackBlockPrimary = Color(0xFF1565C0);
  static const Color trackBlockDeep = Color(0xFF0D47A1);
  static const Color trackBlockCellBorder = Color(0xFFFFFFFF);

  static const Color playerOrange = Color(0xFFFF8F00);
  static const Color filledSlotOrange = Color(0xFFFB8C00);
  static const Color playerOrangeDark = Color(0xFFE65100);

  /// Extra Life square vibrant emerald-green palette.
  static const Color extraLifeGreenLight = Color(0xFF34D399);
  static const Color extraLifeGreen = Color(0xFF10B981);
  static const Color extraLifeGreenDark = Color(0xFF047857);

  static const Color lockedWallFill = Color(0xFF0B1120);
  static const Color lockedWallAccent = Color(0xFF1E293B);
  static const Color dangerHighlight = Color(0xFFEF4444);
}
