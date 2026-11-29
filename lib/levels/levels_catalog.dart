import '../game/game_config.dart';
import 'level_definition.dart';

/// 5-level campaign for **Fastris**:
/// - Dynamic, lively conveyor speeds paired with generous, frequent open spaces
///   so skilled players can weave rapidly and chain fast brick-fill streaks!
/// - Multi-colored 2D columns & alternating opposite directions in higher levels!
class LevelsCatalog {
  LevelsCatalog._();

  static const List<LevelDefinition> all = [
    _level1Fundamentals,
    _level2ExpandingTracks,
    _level3OpposingDirections,
    _level4Deception,
    _level5Mastery,
  ];

  // ---------------------------------------------------------------------------
  // LEVEL 1: DYNAMIC FLOW — Lively Top-to-Bottom, Wide Open Spaces!
  // ---------------------------------------------------------------------------
  static const LevelDefinition _level1Fundamentals = LevelDefinition(
    levelNumber: 1,
    title: 'Dynamic Flow',
    subtitle: 'Lively top-to-bottom rhythm with wide open spaces!',
    strategyTip:
        'Zip through the wide open inner gaps to fill outer columns first — grab green +1 ♥ squares!',
    leftTracks: [
      // Left Outer: Short 2-brick clusters + wide 3-space & 2-space openings!
      TrackDefinition(
        speedUnitsPerSec: 1.32,
        direction: TrackDirection.down,
        initialPhaseOffset: 0.5,
        colorTheme: TrackColorTheme.emeraldTeal,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      // Left Inner: Generous 3-space doorways so darting across feels empowering!
      TrackDefinition(
        speedUnitsPerSec: 1.25,
        direction: TrackDirection.down,
        initialPhaseOffset: 4.5,
        colorTheme: TrackColorTheme.cobaltBlue,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
    ],
    rightTracks: [
      TrackDefinition(
        speedUnitsPerSec: 1.25,
        direction: TrackDirection.down,
        initialPhaseOffset: 1.0,
        colorTheme: TrackColorTheme.cobaltBlue,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.32,
        direction: TrackDirection.down,
        initialPhaseOffset: 5.5,
        colorTheme: TrackColorTheme.emeraldTeal,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(1),
        ],
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // LEVEL 2: CASCADE SPECTRUM — 6 Colorful Columns, Brisk Flow & Wide Openings!
  // ---------------------------------------------------------------------------
  static const LevelDefinition _level2ExpandingTracks = LevelDefinition(
    levelNumber: 2,
    title: 'Cascade Spectrum',
    subtitle: '6 colorful fast columns with generous open windows!',
    strategyTip:
        'Chain across the corridors smoothly and watch for green +1 ♥ Extra Life squares!',
    leftTracks: [
      TrackDefinition(
        speedUnitsPerSec: 1.60,
        direction: TrackDirection.down,
        initialPhaseOffset: 0.5,
        colorTheme: TrackColorTheme.magentaRose,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.70,
        direction: TrackDirection.down,
        initialPhaseOffset: 4.0,
        colorTheme: TrackColorTheme.emeraldTeal,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(2),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.55,
        direction: TrackDirection.down,
        initialPhaseOffset: 7.2,
        colorTheme: TrackColorTheme.cobaltBlue,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
    ],
    rightTracks: [
      TrackDefinition(
        speedUnitsPerSec: 1.55,
        direction: TrackDirection.down,
        initialPhaseOffset: 2.5,
        colorTheme: TrackColorTheme.cobaltBlue,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.70,
        direction: TrackDirection.down,
        initialPhaseOffset: 5.8,
        colorTheme: TrackColorTheme.emeraldTeal,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(2),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.60,
        direction: TrackDirection.down,
        initialPhaseOffset: 8.6,
        colorTheme: TrackColorTheme.magentaRose,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(1),
        ],
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // LEVEL 3: CROSS-TRAFFIC — Opposite Directions + Color-Coded Fast Lanes!
  // ---------------------------------------------------------------------------
  static const LevelDefinition _level3OpposingDirections = LevelDefinition(
    levelNumber: 3,
    title: 'Cross-Traffic',
    subtitle: 'Opposite directions per column — wide windows, fast pace!',
    strategyTip:
        'Each column alternates DOWN and UP — weave rapidly through the big open spaces!',
    leftTracks: [
      TrackDefinition(
        speedUnitsPerSec: 1.85,
        direction: TrackDirection.down,
        initialPhaseOffset: 0.0,
        colorTheme: TrackColorTheme.emeraldTeal,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.92,
        direction: TrackDirection.up,
        initialPhaseOffset: 3.5,
        colorTheme: TrackColorTheme.electricViolet,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.80,
        direction: TrackDirection.down,
        initialPhaseOffset: 6.8,
        colorTheme: TrackColorTheme.cobaltBlue,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
    ],
    rightTracks: [
      TrackDefinition(
        speedUnitsPerSec: 1.80,
        direction: TrackDirection.up,
        initialPhaseOffset: 1.8,
        colorTheme: TrackColorTheme.electricViolet,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.92,
        direction: TrackDirection.down,
        initialPhaseOffset: 5.2,
        colorTheme: TrackColorTheme.cobaltBlue,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.85,
        direction: TrackDirection.up,
        initialPhaseOffset: 8.1,
        colorTheme: TrackColorTheme.magentaRose,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(1),
        ],
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // LEVEL 4: PRISM DECEPTION — Fast Opposite Belts, Wide Openings + 0.76x Fake Gaps!
  // ---------------------------------------------------------------------------
  static const LevelDefinition _level4Deception = LevelDefinition(
    levelNumber: 4,
    title: 'Prism Deception',
    subtitle: 'Fast alternating belts, wide openings & 0.76x Fake Gaps!',
    strategyTip:
        'Fly through the 2x–3x spaces, skip the narrow 0.76x Fake Gaps, and stock up on +1 ♥ lives!',
    leftTracks: [
      TrackDefinition(
        speedUnitsPerSec: 2.05,
        direction: TrackDirection.down,
        initialPhaseOffset: 0.4,
        colorTheme: TrackColorTheme.magentaRose,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.fakeGap(0.76),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 2.10,
        direction: TrackDirection.up,
        initialPhaseOffset: 4.1,
        colorTheme: TrackColorTheme.electricViolet,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.fakeGap(0.76),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(2),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.95,
        direction: TrackDirection.down,
        initialPhaseOffset: 7.5,
        colorTheme: TrackColorTheme.emeraldTeal,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.fakeGap(0.78),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.85,
        direction: TrackDirection.up,
        initialPhaseOffset: 2.3,
        colorTheme: TrackColorTheme.royalIndigo,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
        ],
      ),
    ],
    rightTracks: [
      TrackDefinition(
        speedUnitsPerSec: 1.85,
        direction: TrackDirection.down,
        initialPhaseOffset: 5.9,
        colorTheme: TrackColorTheme.cobaltBlue,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.95,
        direction: TrackDirection.up,
        initialPhaseOffset: 1.7,
        colorTheme: TrackColorTheme.electricViolet,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.fakeGap(0.78),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 2.10,
        direction: TrackDirection.down,
        initialPhaseOffset: 8.3,
        colorTheme: TrackColorTheme.emeraldTeal,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.fakeGap(0.76),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(2),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 2.05,
        direction: TrackDirection.up,
        initialPhaseOffset: 3.2,
        colorTheme: TrackColorTheme.magentaRose,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.fakeGap(0.76),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(1),
        ],
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // LEVEL 5: NEON MASTERY — 10 Fast Rainbow Columns, Wide Windows & Fake Gaps!
  // ---------------------------------------------------------------------------
  static const LevelDefinition _level5Mastery = LevelDefinition(
    levelNumber: 5,
    title: 'Neon Mastery',
    subtitle: '10 high-speed rainbow columns with wide skill windows!',
    strategyTip:
        'Surf the fast open spaces, collect +1 ♥ squares, and clear from the 5th outer lane in!',
    leftTracks: [
      TrackDefinition(
        speedUnitsPerSec: 2.35,
        direction: TrackDirection.down,
        initialPhaseOffset: 0.0,
        colorTheme: TrackColorTheme.magentaRose,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.fakeGap(0.76),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.95,
        direction: TrackDirection.up,
        initialPhaseOffset: 3.6,
        colorTheme: TrackColorTheme.electricViolet,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.fakeGap(0.78),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(2),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 2.50,
        direction: TrackDirection.down,
        initialPhaseOffset: 7.0,
        colorTheme: TrackColorTheme.emeraldTeal,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.fakeGap(0.80),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 2.15,
        direction: TrackDirection.up,
        initialPhaseOffset: 2.1,
        colorTheme: TrackColorTheme.royalIndigo,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.90,
        direction: TrackDirection.down,
        initialPhaseOffset: 5.5,
        colorTheme: TrackColorTheme.cobaltBlue,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(4),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
    ],
    rightTracks: [
      TrackDefinition(
        speedUnitsPerSec: 1.90,
        direction: TrackDirection.up,
        initialPhaseOffset: 4.4,
        colorTheme: TrackColorTheme.electricViolet,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(4),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 2.15,
        direction: TrackDirection.down,
        initialPhaseOffset: 1.1,
        colorTheme: TrackColorTheme.cobaltBlue,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 2.50,
        direction: TrackDirection.up,
        initialPhaseOffset: 6.3,
        colorTheme: TrackColorTheme.magentaRose,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.fakeGap(0.80),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(1),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 1.95,
        direction: TrackDirection.down,
        initialPhaseOffset: 9.0,
        colorTheme: TrackColorTheme.emeraldTeal,
        segments: [
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.fakeGap(0.78),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(2),
        ],
      ),
      TrackDefinition(
        speedUnitsPerSec: 2.35,
        direction: TrackDirection.up,
        initialPhaseOffset: 5.0,
        colorTheme: TrackColorTheme.royalIndigo,
        segments: [
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.fakeGap(0.76),
          TrackSegmentSpec.bricks(1),
          TrackSegmentSpec.spaces(3),
          TrackSegmentSpec.bricks(2),
          TrackSegmentSpec.spaces(2),
          TrackSegmentSpec.bricks(1),
        ],
      ),
    ],
  );
}
