import '../game/game_config.dart';

/// Scroll direction of a vertical conveyor column.
enum TrackDirection {
  up,
  down;

  double get sign => this == TrackDirection.down ? 1.0 : -1.0;
}

/// Kind of element in a looping conveyor belt pattern.
enum TrackSegmentKind {
  solidBrick,
  emptySlot,
  fakeGap,
}

/// Specification for segments in a [TrackDefinition].
class TrackSegmentSpec {
  const TrackSegmentSpec.bricks(int units)
      : assert(units >= 1),
        kind = TrackSegmentKind.solidBrick,
        count = units,
        heightUnits = units * 1.0;

  const TrackSegmentSpec.spaces(int units)
      : assert(units >= 1),
        kind = TrackSegmentKind.emptySlot,
        count = units,
        heightUnits = units * 1.0;

  const TrackSegmentSpec.fakeGap([
    double gapHeight = GameConfig.defaultFakeGapSize,
  ])  : assert(
          gapHeight >= GameConfig.minFakeGapSize &&
              gapHeight <= GameConfig.maxFakeGapSize,
        ),
        kind = TrackSegmentKind.fakeGap,
        count = 1,
        heightUnits = gapHeight;

  final TrackSegmentKind kind;
  final int count;
  final double heightUnits;
}

/// Blueprint for a single moving conveyor column, including its 2D color theme!
class TrackDefinition {
  const TrackDefinition({
    required this.speedUnitsPerSec,
    required this.direction,
    required this.initialPhaseOffset,
    required this.segments,
    this.colorTheme = TrackColorTheme.cobaltBlue,
  });

  final double speedUnitsPerSec;
  final TrackDirection direction;
  final double initialPhaseOffset;
  final List<TrackSegmentSpec> segments;
  final TrackColorTheme colorTheme;

  int get targetSlotCount => segments
      .where((s) => s.kind == TrackSegmentKind.emptySlot)
      .fold<int>(0, (sum, s) => sum + s.count);

  double get totalPatternHeight =>
      segments.fold<double>(0.0, (sum, item) => sum + item.heightUnits);
}

/// Blueprint for a playable level in **Fastris**.
class LevelDefinition {
  const LevelDefinition({
    required this.levelNumber,
    required this.title,
    required this.subtitle,
    required this.strategyTip,
    required this.leftTracks,
    required this.rightTracks,
  });

  final int levelNumber;
  final String title;
  final String subtitle;
  final String strategyTip;
  final List<TrackDefinition> leftTracks;
  final List<TrackDefinition> rightTracks;

  int get totalMovingTracks => leftTracks.length + rightTracks.length;
}
