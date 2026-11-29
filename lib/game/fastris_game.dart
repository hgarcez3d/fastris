import 'dart:math' as math;
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../components/arena_background.dart';
import '../components/conveyor_track.dart';
import '../components/extra_life_pickup.dart';
import '../components/fx_particles.dart';
import '../components/player_block.dart';
import '../levels/level_definition.dart';
import '../levels/levels_catalog.dart';
import 'audio_service.dart';
import 'game_config.dart';
import 'game_state.dart';

/// Kind of horizontal lane across the **Fastris** board (matching PDF Slides 1–4).
enum BoardLaneKind {
  movingTrack,
  safeCorridor,
  centerStart,
}

/// Geometry descriptor for a vertical lane on the board.
class BoardLane {
  const BoardLane({
    required this.index,
    required this.kind,
    required this.xLeftUnits,
    required this.widthUnits,
  });

  final int index;
  final BoardLaneKind kind;
  final double xLeftUnits;
  final double widthUnits;

  double get xRightUnits => xLeftUnits + widthUnits;
  double get xCenterUnits => xLeftUnits + widthUnits * 0.5;
}

/// Viewport conversion metrics mapping logical `1.0` brick units to Flame pixels.
class ArenaMetrics {
  const ArenaMetrics({
    required this.canvasWidth,
    required this.canvasHeight,
    required this.pixelsPerUnit,
    required this.boardLeftPx,
    required this.boardRightPx,
    required this.arenaHeightUnits,
  });

  const ArenaMetrics.zero()
      : canvasWidth = 0,
        canvasHeight = 0,
        pixelsPerUnit = 0,
        boardLeftPx = 0,
        boardRightPx = 0,
        arenaHeightUnits = 11.0;

  final double canvasWidth;
  final double canvasHeight;
  final double pixelsPerUnit;
  final double boardLeftPx;
  final double boardRightPx;
  final double arenaHeightUnits;

  double toScreenX(double xUnits) => boardLeftPx + xUnits * pixelsPerUnit;
  double toScreenY(double yUnits) => yUnits * pixelsPerUnit;
}

/// Core Flame 2D engine for **Fastris**.
class FastrisGame extends FlameGame with KeyboardEvents {
  FastrisGame({int initialLevelIndex = 0})
      : _currentLevelIndex =
            initialLevelIndex.clamp(0, LevelsCatalog.all.length - 1) {
    final lvl = LevelsCatalog.all[_currentLevelIndex];
    final totalTracks = lvl.totalMovingTracks;
    final totalSlots = _countLevelSlots(lvl);
    hudNotifier = ValueNotifier<FastrisHudSnapshot>(
      FastrisHudSnapshot(
        levelNumber: lvl.levelNumber,
        totalLevels: LevelsCatalog.all.length,
        levelTitle: lvl.title,
        levelSubtitle: lvl.subtitle,
        columnsRemaining: totalTracks,
        totalTrackColumns: totalTracks,
        slotsFilled: 0,
        totalSlots: totalSlots,
        lives: GameConfig.startingLives,
        maxLives: GameConfig.maxLives,
        controlMode: _controlMode,
        phase: GamePlayPhase.playing,
      ),
    );
    _rebuildLaneGeometry(lvl);
  }

  late final ValueNotifier<FastrisHudSnapshot> hudNotifier;
  final FastrisAudioService audio = FastrisAudioService();

  int _currentLevelIndex;
  ControlMode _controlMode = ControlMode.dpadSwipe;
  GamePlayPhase _phase = GamePlayPhase.playing;
  FailReason? _failReason;

  ArenaMetrics metrics = const ArenaMetrics.zero();

  final List<BoardLane> lanes = [];
  int _centerLaneIndex = 0;
  double _totalBoardWidthUnits = 8.0;

  final ArenaBackgroundComponent _background = ArenaBackgroundComponent();
  final PlayerBlockComponent player = PlayerBlockComponent();
  final FxParticlesComponent _fx = FxParticlesComponent();
  final Map<int, ConveyorTrackComponent> _tracksByLane = {};
  ExtraLifePickupComponent? activeExtraLifePickup;

  // Lives & Extra Life spawner
  int _lives = GameConfig.startingLives;
  double _extraLifeSpawnTimer = 5.0;

  // Active empty-space matching state
  ConveyorTrackComponent? _dwellingTrack;
  int? _dwellingItemIndex;
  VisibleBeltItemSpan? _dwellingSpan;
  double _dwellTimer = 0.0;
  int _streakCombo = 0;

  // Input & juice state
  bool isActivelyDragging = false;
  double _recentHorizontalDragSpeed = 0.0;
  double _postTeleportInputCooldown = 0.0;
  final Set<LogicalKeyboardKey> _heldLeftKeys = {};
  final Set<LogicalKeyboardKey> _heldRightKeys = {};
  final Set<LogicalKeyboardKey> _heldUpKeys = {};
  final Set<LogicalKeyboardKey> _heldDownKeys = {};

  double _shakeTimer = 0.0;
  double _shakeDuration = 0.2;
  double _shakeIntensityPx = 0.0;
  final math.Random _rng = math.Random();

  LevelDefinition get currentLevel => LevelsCatalog.all[_currentLevelIndex];
  int get currentLevelIndex => _currentLevelIndex;
  int get lives => _lives;
  set lives(int value) {
    _lives = value.clamp(0, GameConfig.maxLives);
    _publishHud();
  }
  ControlMode get controlMode => _controlMode;
  bool get isPlaying => _phase == GamePlayPhase.playing;
  BoardLane get centerStartLane => lanes[_centerLaneIndex];
  double get totalBoardWidthUnits => _totalBoardWidthUnits;

  static int _countLevelSlots(LevelDefinition level) {
    int sum = 0;
    for (final t in level.leftTracks) {
      sum += t.targetSlotCount;
    }
    for (final t in level.rightTracks) {
      sum += t.targetSlotCount;
    }
    return sum;
  }

  void _rebuildLaneGeometry(LevelDefinition lvl) {
    lanes.clear();
    double cursorX = 0.0;
    int idx = 0;

    // Left moving tracks separated by safe 1.0x corridors
    for (int i = 0; i < lvl.leftTracks.length; i++) {
      lanes.add(
        BoardLane(
          index: idx++,
          kind: BoardLaneKind.movingTrack,
          xLeftUnits: cursorX,
          widthUnits: GameConfig.unitSize,
        ),
      );
      cursorX += GameConfig.unitSize;

      if (i < lvl.leftTracks.length - 1) {
        lanes.add(
          BoardLane(
            index: idx++,
            kind: BoardLaneKind.safeCorridor,
            xLeftUnits: cursorX,
            widthUnits: GameConfig.corridorWidthUnits,
          ),
        );
        cursorX += GameConfig.corridorWidthUnits;
      }
    }

    // Center Start Lane (User Start Point)
    _centerLaneIndex = idx;
    lanes.add(
      BoardLane(
        index: idx++,
        kind: BoardLaneKind.centerStart,
        xLeftUnits: cursorX,
        widthUnits: GameConfig.centerSafeWidthUnits,
      ),
    );
    cursorX += GameConfig.centerSafeWidthUnits;

    // Right moving tracks separated by safe 1.0x corridors
    for (int i = 0; i < lvl.rightTracks.length; i++) {
      lanes.add(
        BoardLane(
          index: idx++,
          kind: BoardLaneKind.movingTrack,
          xLeftUnits: cursorX,
          widthUnits: GameConfig.unitSize,
        ),
      );
      cursorX += GameConfig.unitSize;

      if (i < lvl.rightTracks.length - 1) {
        lanes.add(
          BoardLane(
            index: idx++,
            kind: BoardLaneKind.safeCorridor,
            xLeftUnits: cursorX,
            widthUnits: GameConfig.corridorWidthUnits,
          ),
        );
        cursorX += GameConfig.corridorWidthUnits;
      }
    }

    _totalBoardWidthUnits = cursorX;
  }

  @override
  Color backgroundColor() => GameConfig.arenaBackground;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await add(_background);
    _buildLevelComponents(resetPlayer: true);
  }

  @override
  void onGameResize(Vector2 size) {
    final oldHeightUnits = metrics.arenaHeightUnits;
    super.onGameResize(size);
    _recomputeMetrics(size.x, size.y);

    if (!isLoaded) return;

    if (oldHeightUnits > 0 && metrics.arenaHeightUnits > 0) {
      final ratio = (player.yUnits / oldHeightUnits).clamp(0.08, 0.92);
      player.yUnits = (ratio * metrics.arenaHeightUnits)
          .clamp(0.5, math.max(0.6, metrics.arenaHeightUnits - 0.5));
    }
  }

  void _recomputeMetrics(double width, double height) {
    if (width <= 0 || height <= 0) return;

    final desiredWidthUnits =
        _totalBoardWidthUnits + GameConfig.arenaSideMarginUnits * 2.0;

    // Keep at least ~10.2 vertical brick units visible on screen (matching Slides 1–4)
    final ppu = math.min(width / desiredWidthUnits, height / 10.2);
    final boardWidthPx = _totalBoardWidthUnits * ppu;
    final boardLeftPx = (width - boardWidthPx) * 0.5;
    final arenaHeightUnits = height / ppu;

    metrics = ArenaMetrics(
      canvasWidth: width,
      canvasHeight: height,
      pixelsPerUnit: ppu,
      boardLeftPx: boardLeftPx,
      boardRightPx: boardLeftPx + boardWidthPx,
      arenaHeightUnits: arenaHeightUnits,
    );
  }

  // ---------------------------------------------------------------------------
  // LEVEL MANAGEMENT & PUBLIC CONTROLS
  // ---------------------------------------------------------------------------

  void loadLevel(int levelIndex) {
    _currentLevelIndex = levelIndex.clamp(0, LevelsCatalog.all.length - 1);
    _rebuildLaneGeometry(currentLevel);
    if (hasLayout) {
      _recomputeMetrics(size.x, size.y);
    }
    _buildLevelComponents(resetPlayer: true);
  }

  void restartLevel() => loadLevel(_currentLevelIndex);

  void nextLevel() {
    final next = (_currentLevelIndex + 1) % LevelsCatalog.all.length;
    loadLevel(next);
  }

  @override
  void onRemove() {
    audio.dispose();
    super.onRemove();
  }

  void toggleMute() {
    audio.toggleMute();
    _publishHud();
  }

  void toggleControlMode() {
    setControlMode(
      _controlMode == ControlMode.dpadSwipe
          ? ControlMode.relativeDrag
          : ControlMode.dpadSwipe,
    );
  }

  void setControlMode(ControlMode mode) {
    if (_controlMode == mode) return;
    _controlMode = mode;
    isActivelyDragging = false;
    player.heldVerticalInput = 0.0;
    _publishHud();
  }

  void _buildLevelComponents({required bool resetPlayer}) {
    for (final t in _tracksByLane.values) {
      t.removeFromParent();
    }
    _tracksByLane.clear();
    activeExtraLifePickup?.removeFromParent();
    activeExtraLifePickup = null;
    player.removeFromParent();
    _fx.removeFromParent();
    _fx.clearAll();

    _phase = GamePlayPhase.playing;
    _failReason = null;
    _lives = GameConfig.startingLives;
    _extraLifeSpawnTimer = 5.0;
    _streakCombo = 0;
    _clearDwellState();
    isActivelyDragging = false;
    _recentHorizontalDragSpeed = 0.0;
    _postTeleportInputCooldown = 0.0;
    _heldLeftKeys.clear();
    _heldRightKeys.clear();
    _heldUpKeys.clear();
    _heldDownKeys.clear();

    final lvl = currentLevel;
    int leftIdx = 0;
    int rightIdx = 0;

    for (final lane in lanes) {
      if (lane.kind != BoardLaneKind.movingTrack) continue;

      final isLeft = lane.index < _centerLaneIndex;
      final def = isLeft ? lvl.leftTracks[leftIdx++] : lvl.rightTracks[rightIdx++];

      final comp = ConveyorTrackComponent(
        laneIndex: lane.index,
        xLeftUnits: lane.xLeftUnits,
        widthUnits: lane.widthUnits,
        isLeftSide: isLeft,
        definition: def,
      )..onLineFused = _handleTrackFusedIntoStraightLine;

      _tracksByLane[lane.index] = comp;
      add(comp);
    }

    add(player);
    add(_fx);

    if (resetPlayer) {
      player.resetToCenterSpawn(
        centerLane: centerStartLane,
        arenaHeightUnits: metrics.arenaHeightUnits,
        withFlash: true,
      );
    }

    _publishHud();
  }

  // ---------------------------------------------------------------------------
  // INPUT HANDLERS
  // ---------------------------------------------------------------------------

  void onStepHorizontal(int deltaLanes) {
    if (!isPlaying || _postTeleportInputCooldown > 0) return;
    isActivelyDragging = false;
    player.stepHorizontal(deltaLanes);
  }

  void onStepVerticalTap(int directionSign) {
    if (!isPlaying || _postTeleportInputCooldown > 0) return;
    isActivelyDragging = false;
    player.stepVertical(directionSign * GameConfig.verticalTapStepUnits);
  }

  void onSetHorizontalHold(double directionSign) {
    if (!isPlaying) {
      player.heldHorizontalInput = 0.0;
      return;
    }
    player.heldHorizontalInput = directionSign.clamp(-1.0, 1.0);
  }

  void onSetVerticalHold(double directionSign) {
    if (!isPlaying) {
      player.heldVerticalInput = 0.0;
      return;
    }
    player.heldVerticalInput = directionSign.clamp(-1.0, 1.0);
  }

  void onDragStart() {
    if (!isPlaying) return;
    isActivelyDragging = true;
    _recentHorizontalDragSpeed = 0.0;
  }

  void onDragUpdatePixels(Offset deltaPx) {
    if (!isPlaying || metrics.pixelsPerUnit <= 0) return;
    if (_postTeleportInputCooldown > 0) return;

    isActivelyDragging = true;
    final scale = GameConfig.relativeDragGain / metrics.pixelsPerUnit;
    final dxU = deltaPx.dx * scale;
    final dyU = deltaPx.dy * scale;
    _recentHorizontalDragSpeed = (dxU.abs() * 60.0).clamp(0.0, 30.0);
    player.applyRelativeDragDelta(dxU, dyU);
  }

  void onDragEnd() {
    isActivelyDragging = false;
    _recentHorizontalDragSpeed = 0.0;
  }

  void onActionTrigger() {
    if (_phase == GamePlayPhase.gameOver) {
      restartLevel();
      return;
    }
    if (_phase == GamePlayPhase.won) {
      nextLevel();
      return;
    }
    if (isPlaying &&
        _dwellingTrack != null &&
        _dwellingSpan != null &&
        _dwellingSpan!.item.isUnfilledSpace) {
      _placeBrickInTrackSlot(_dwellingTrack!, _dwellingSpan!);
    }
  }

  KeyEventResult handleFlutterKeyEvent(KeyEvent event) {
    final key = event.logicalKey;

    if (event is KeyDownEvent || event is KeyRepeatEvent) {
      audio.onUserGestureUnlock();
      if (event is KeyDownEvent && key == LogicalKeyboardKey.keyM) {
        toggleMute();
        return KeyEventResult.handled;
      }
      if (event is KeyDownEvent && key == LogicalKeyboardKey.keyR) {
        restartLevel();
        return KeyEventResult.handled;
      }
      if (event is KeyDownEvent &&
          (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.enter)) {
        onActionTrigger();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowLeft ||
          key == LogicalKeyboardKey.keyA) {
        _heldLeftKeys.add(key);
        _syncKeyboardHold();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowRight ||
          key == LogicalKeyboardKey.keyD) {
        _heldRightKeys.add(key);
        _syncKeyboardHold();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.keyW) {
        _heldUpKeys.add(key);
        _syncKeyboardHold();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowDown ||
          key == LogicalKeyboardKey.keyS) {
        _heldDownKeys.add(key);
        _syncKeyboardHold();
        return KeyEventResult.handled;
      }
    } else if (event is KeyUpEvent) {
      final removed = _heldLeftKeys.remove(key) |
          _heldRightKeys.remove(key) |
          _heldUpKeys.remove(key) |
          _heldDownKeys.remove(key);
      if (removed) {
        _syncKeyboardHold();
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    return handleFlutterKeyEvent(event);
  }

  void _syncKeyboardHold() {
    if (_heldLeftKeys.isNotEmpty && _heldRightKeys.isEmpty) {
      onSetHorizontalHold(-1.0);
    } else if (_heldRightKeys.isNotEmpty && _heldLeftKeys.isEmpty) {
      onSetHorizontalHold(1.0);
    } else {
      onSetHorizontalHold(0.0);
    }

    if (_heldUpKeys.isNotEmpty && _heldDownKeys.isEmpty) {
      onSetVerticalHold(-1.0);
    } else if (_heldDownKeys.isNotEmpty && _heldUpKeys.isEmpty) {
      onSetVerticalHold(1.0);
    } else {
      onSetVerticalHold(0.0);
    }
  }

  // ---------------------------------------------------------------------------
  // LANE HELPERS & SOLID STRAIGHT-LINE BARRIERS
  // ---------------------------------------------------------------------------

  int findLaneIndexAtX(double xUnits) {
    for (int i = 0; i < lanes.length; i++) {
      if (xUnits < lanes[i].xRightUnits) return i;
    }
    return math.max(0, lanes.length - 1);
  }

  bool isLaneCompletedWall(int laneIndex) =>
      _tracksByLane[laneIndex]?.isLineComplete ?? false;

  /// Helper returning the world-Y center of a visible unfilled 1x1 space in [laneIndex].
  double? findVisibleOpenSlotCenterY(int laneIndex) {
    final track = _tracksByLane[laneIndex];
    if (track == null || track.isLineComplete) return null;
    for (final span in track.visibleSpans(
      minYUnits: 1.0,
      maxYUnits: metrics.arenaHeightUnits - 1.0,
    )) {
      if (span.item.isUnfilledSpace &&
          span.centerUnits >= 0.8 &&
          span.centerUnits <= metrics.arenaHeightUnits - 0.8) {
        return span.centerUnits;
      }
    }
    return null;
  }

  /// Returns `true` if there is any unfinished moving track further outside
  /// [track] on the same side of the Center Start Lane.
  bool _hasUnfinishedOuterTrackBeyond(ConveyorTrackComponent track) {
    if (track.isLeftSide) {
      for (final entry in _tracksByLane.entries) {
        if (entry.key < track.laneIndex && !entry.value.isLineComplete) {
          return true;
        }
      }
    } else {
      for (final entry in _tracksByLane.entries) {
        if (entry.key > track.laneIndex && !entry.value.isLineComplete) {
          return true;
        }
      }
    }
    return false;
  }

  /// Prevents crossing any completed Solid Straight Line column.
  double clampHorizontalAgainstLockedWalls({
    required double fromXUnits,
    required double toXUnits,
  }) {
    final maxX = math.max(0.5, _totalBoardWidthUnits - 0.5);
    double result = toXUnits.clamp(0.5, maxX);

    if (result < fromXUnits) {
      for (final t in _tracksByLane.values) {
        if (!t.isLineComplete) continue;
        final stopX = t.xRightUnits + 0.5;
        if (fromXUnits >= stopX - 0.06 && result < stopX) {
          result = stopX;
        }
      }
    } else if (result > fromXUnits) {
      for (final t in _tracksByLane.values) {
        if (!t.isLineComplete) continue;
        final stopX = t.xLeftUnits - 0.5;
        if (fromXUnits <= stopX + 0.06 && result > stopX) {
          result = stopX;
        }
      }
    }
    return result;
  }

  // ---------------------------------------------------------------------------
  // CORE SPACE-MATCHING, PASS-THROUGH & HORIZONTAL COLLISION ENGINE
  // ---------------------------------------------------------------------------

  @override
  void update(double dt) {
    final safeDt = math.min(dt, 0.05);
    super.update(safeDt);

    if (_shakeTimer > 0) {
      _shakeTimer = math.max(0.0, _shakeTimer - safeDt);
    }
    if (_postTeleportInputCooldown > 0) {
      _postTeleportInputCooldown =
          math.max(0.0, _postTeleportInputCooldown - safeDt);
    }
    _recentHorizontalDragSpeed *= 0.85;

    if (!isPlaying || metrics.pixelsPerUnit <= 0) return;

    _updateExtraLifeSpawnerAndCollection(safeDt);
    _evaluateSpaceMatchingAndCollisions(safeDt);
  }

  void _updateExtraLifeSpawnerAndCollection(double dt) {
    final pickup = activeExtraLifePickup;
    if (pickup != null) {
      if (pickup.parent == null || pickup.collected) {
        activeExtraLifePickup = null;
      } else if (player.hitboxUnits.overlaps(pickup.pickupBoundsUnits)) {
        pickup.collected = true;
        pickup.removeFromParent();
        activeExtraLifePickup = null;
        _lives = math.min(GameConfig.maxLives, _lives + 1);
        audio.playExtraLife();
        _fx.spawnExtraLifeCollectedBurst(pickup.xUnits, pickup.currentYUnits);
        _publishHud();
        return;
      }
    }

    if (activeExtraLifePickup == null && _lives < GameConfig.maxLives) {
      _extraLifeSpawnTimer -= dt;
      if (_extraLifeSpawnTimer <= 0) {
        _spawnExtraLifeInReachableCorridor();
        _extraLifeSpawnTimer = GameConfig.extraLifeSpawnMinSeconds +
            _rng.nextDouble() *
                (GameConfig.extraLifeSpawnMaxSeconds -
                    GameConfig.extraLifeSpawnMinSeconds);
      }
    }
  }

  /// Spawns a Green +1 ♥ Extra Life Square inside a reachable Safe Corridor!
  ExtraLifePickupComponent? _spawnExtraLifeInReachableCorridor() {
    final candidateLanes = <BoardLane>[];
    for (final lane in lanes) {
      if (lane.kind != BoardLaneKind.safeCorridor) continue;
      // Ensure no completed straight-line wall blocks access from Center Start!
      bool blocked = false;
      if (lane.index < _centerLaneIndex) {
        for (int c = lane.index + 1; c < _centerLaneIndex; c++) {
          if (isLaneCompletedWall(c)) blocked = true;
        }
      } else {
        for (int c = _centerLaneIndex + 1; c < lane.index; c++) {
          if (isLaneCompletedWall(c)) blocked = true;
        }
      }
      if (!blocked) candidateLanes.add(lane);
    }

    final chosenLane = candidateLanes.isNotEmpty
        ? candidateLanes[_rng.nextInt(candidateLanes.length)]
        : centerStartLane;

    final minY = 1.6;
    final maxY = math.max(2.2, metrics.arenaHeightUnits - 1.6);
    final spawnY = minY + _rng.nextDouble() * (maxY - minY);

    final pickup = ExtraLifePickupComponent(
      xUnits: chosenLane.xCenterUnits,
      baseYUnits: spawnY,
    );
    activeExtraLifePickup = pickup;
    // Add right before `_fx` so particles render above pickups
    add(pickup);
    return pickup;
  }

  void _evaluateSpaceMatchingAndCollisions(double dt) {
    for (final t in _tracksByLane.values) {
      t.activeDwellItemIndex = null;
      t.activeDwellProgress = 0.0;
    }

    final box = player.hitboxUnits;
    bool matchedOpenSpace = false;

    for (final track in _tracksByLane.values) {
      if (track.isLineComplete) continue;

      final overlapX = math.min(box.right, track.xRightUnits) -
          math.max(box.left, track.xLeftUnits);
      if (overlapX <= 0.015) continue;

      // 1. Check if the player's square matches an open >= 1.0x empty space run!
      final openRuns = track.openRunsInRange(
        minYUnits: player.yUnits - 3.5,
        maxYUnits: player.yUnits + 3.5,
      );

      ContiguousOpenRun? fittingRun;
      for (final run in openRuns) {
        // Check if player square entered within the open space (with entry tolerance)
        final minAllowedCenter =
            run.topUnits + 0.5 - GameConfig.gapEntryAssistToleranceY;
        final maxAllowedCenter =
            run.bottomUnits - 0.5 + GameConfig.gapEntryAssistToleranceY;
        if (player.yUnits >= minAllowedCenter &&
            player.yUnits <= maxAllowedCenter) {
          fittingRun = run;
          break;
        }
      }

      if (fittingRun != null) {
        // Inside a valid open empty space! Keep player safely clear of the
        // bounding top/bottom bricks while crossing or locking in as a brick.
        final safeMinY = fittingRun.topUnits + 0.5;
        final safeMaxY = math.max(safeMinY, fittingRun.bottomUnits - 0.5);
        player.yUnits = player.yUnits
            .clamp(safeMinY, safeMaxY)
            .clamp(0.5, math.max(0.6, metrics.arenaHeightUnits - 0.5));

        final distFromTrackCenter =
            (player.xUnits - track.xCenterUnits).abs();

        if (distFromTrackCenter <= GameConfig.slotCaptureToleranceX) {
          matchedOpenSpace = true;
          final targetSlot = fittingRun.closestSlotTo(player.yUnits);

          // Gently align onto the exact 1x1 cell center so placed bricks stack flush!
          final pull = (16.0 * dt).clamp(0.0, 1.0);
          player.yUnits = (player.yUnits +
                  (targetSlot.centerUnits - player.yUnits) * pull)
              .clamp(0.5, math.max(0.6, metrics.arenaHeightUnits - 0.5));

          final hasOuterBeyond = _hasUnfinishedOuterTrackBeyond(track);
          final dwellNeeded = hasOuterBeyond
              ? GameConfig.innerColumnDwellSeconds
              : GameConfig.outerColumnDwellSeconds;

          // If the player is actively holding horizontal movement or dragging fast
          // across an INNER track to reach an outer lane, let them glide straight through!
          final isTransitingAcrossInner = hasOuterBeyond &&
              (player.heldHorizontalInput.abs() > 0.1 ||
                  _recentHorizontalDragSpeed > 4.0);

          if (!isTransitingAcrossInner) {
            if (_dwellingTrack == track &&
                _dwellingItemIndex == targetSlot.item.index) {
              _dwellTimer += dt;
            } else {
              _dwellingTrack = track;
              _dwellingItemIndex = targetSlot.item.index;
              _dwellTimer = dt;
            }
            _dwellingSpan = targetSlot;
          } else {
            _dwellTimer = 0.0;
          }

          final progress = (_dwellTimer / dwellNeeded).clamp(0.0, 1.0);
          track.activeDwellItemIndex = targetSlot.item.index;
          track.activeDwellProgress = progress;

          if (GameConfig.slotFillMode == SlotFillMode.autoDwell &&
              _dwellTimer >= dwellNeeded) {
            _placeBrickInTrackSlot(track, targetSlot);
            return;
          }
        }
        // Because the player fits cleanly inside `fittingRun`, they do NOT crash on this track!
        continue;
      }

      // 2. Otherwise, check if the player touched continuous bricks (or a 0.76x Fake Gap)!
      if (player.shieldTimer > 0) continue;

      final spans = track
          .visibleSpans(
            minYUnits: box.top - 1.0,
            maxYUnits: box.bottom + 1.0,
          )
          .toList();

      for (final span in spans) {
        if (!span.item.isSolidBrick) continue;

        final overlapY = math.min(box.bottom, span.bottomUnits) -
            math.max(box.top, span.topUnits);
        if (overlapY > 0.008) {
          VisibleBeltItemSpan? nearbyFakeGap;
          for (final candidate in spans) {
            if (candidate.item.kind == TrackSegmentKind.fakeGap &&
                player.yUnits >= candidate.topUnits - 0.18 &&
                player.yUnits <= candidate.bottomUnits + 0.18) {
              nearbyFakeGap = candidate;
              break;
            }
          }

          final reason = nearbyFakeGap != null
              ? FailReason.enteredFakeGap
              : FailReason.crushedByBlock;

          if (_lives > 1) {
            // Spend 1 Life and respawn safely on the Main Road with a brief shield!
            _lives -= 1;
            _streakCombo = 0;
            audio.playLifeLost();
            _clearDwellState();
            isActivelyDragging = false;
            _postTeleportInputCooldown = 0.22;

            final hitX = player.xUnits;
            final hitY = player.yUnits;
            _fx.spawnCrashBurst(hitX, hitY);
            _fx.spawnLifeLostPopup(
              hitX,
              hitY,
              label: nearbyFakeGap != null ? 'FAKE GAP! -1 ♥' : '-1 LIFE! ♥',
            );
            _triggerShake(intensityPx: 6.5, duration: 0.24);

            player.resetToCenterSpawn(
              centerLane: centerStartLane,
              arenaHeightUnits: metrics.arenaHeightUnits,
              withFlash: true,
              grantShieldSeconds: GameConfig.respawnShieldSeconds,
            );
            _publishHud();
            return;
          }

          _lives = 0;
          if (nearbyFakeGap != null) {
            track.highlightedCrashItemIndex = nearbyFakeGap.item.index;
          } else {
            track.highlightedCrashItemIndex = span.item.index;
          }
          _triggerGameOver(reason, crashPlayer: true);
          return;
        }
      }
    }

    if (!matchedOpenSpace) {
      _clearDwellState();
    }

    if (hudNotifier.value.isAlignedInTargetSlot != matchedOpenSpace) {
      _publishHud();
    }
  }

  void _placeBrickInTrackSlot(
    ConveyorTrackComponent track,
    VisibleBeltItemSpan slotSpan,
  ) {
    track.fillSpaceWithBrick(slotSpan.item);
    _streakCombo += 1;
    audio.playGapSnap(comboStreak: _streakCombo);

    final slotX = track.xCenterUnits;
    final slotY = slotSpan.centerUnits;

    _clearDwellState();
    _postTeleportInputCooldown = 0.14;

    // Spawn the next playable Orange Square back at the Center Start Point!
    player.resetToCenterSpawn(
      centerLane: centerStartLane,
      arenaHeightUnits: metrics.arenaHeightUnits,
      withFlash: true,
    );

    _fx.spawnGapFilledCelebration(
      slotX: slotX,
      slotY: slotY,
      spawnX: player.xUnits,
      spawnY: player.yUnits,
      comboCount: _streakCombo,
    );
    _fx.spawnTeleportRespawnEffect(player.xUnits, player.yUnits);
    _triggerShake(intensityPx: 2.8, duration: 0.12);

    _publishHud();
  }

  /// Fired when a track finishes its Slide-3 continuous-brick beat and fuses
  /// into a Slide-4 Solid Straight Line!
  void _handleTrackFusedIntoStraightLine(ConveyorTrackComponent fusedTrack) {
    if (!isPlaying) return;

    _fx.spawnColumnLineLockedFireworks(
      colCenterX: fusedTrack.xCenterUnits,
      arenaHeightUnits: metrics.arenaHeightUnits,
    );
    _triggerShake(intensityPx: 5.5, duration: 0.24);

    // 1. Victory: ALL moving columns are now Solid Straight Lines & player is safe in Center!
    final allLocked = _tracksByLane.values.every((t) => t.isLocked);
    if (allLocked) {
      audio.playLevelWin();
      _phase = GamePlayPhase.won;
      _publishHud();
      return;
    }

    audio.playLineLocked();

    // 2. Inside-Out Soft-Lock ("WALL TRAP! Clear outer lanes first!"):
    // Did turning this inner column into a Solid Straight Line cut off any
    // incomplete outer column on the same side?
    bool trappedOuter = false;
    if (fusedTrack.isLeftSide) {
      for (final entry in _tracksByLane.entries) {
        if (entry.key < fusedTrack.laneIndex && !entry.value.isLineComplete) {
          entry.value.isTrappedHighlight = true;
          trappedOuter = true;
        }
      }
    } else {
      for (final entry in _tracksByLane.entries) {
        if (entry.key > fusedTrack.laneIndex && !entry.value.isLineComplete) {
          entry.value.isTrappedHighlight = true;
          trappedOuter = true;
        }
      }
    }

    if (trappedOuter) {
      if (_lives > 1) {
        // Extra Life rescue: breach 1 brick slot back open on the inner wall!
        for (final t in _tracksByLane.values) {
          t.isTrappedHighlight = false;
        }
        _lives -= 1;
        _streakCombo = 0;
        audio.playLifeLost();
        fusedTrack.reopenOneSlotForRescue();
        _fx.spawnLifeLostPopup(
          fusedTrack.xCenterUnits,
          metrics.arenaHeightUnits * 0.45,
          label: 'WALL BREACHED! -1 ♥',
        );
        _publishHud();
        return;
      }

      _lives = 0;
      _triggerGameOver(FailReason.trappedOuterColumns, crashPlayer: false);
      return;
    }

    _publishHud();
  }

  void _triggerGameOver(FailReason reason, {required bool crashPlayer}) {
    _phase = GamePlayPhase.gameOver;
    _failReason = reason;
    audio.playGameOver();
    isActivelyDragging = false;
    player.heldHorizontalInput = 0.0;
    player.heldVerticalInput = 0.0;
    _clearDwellState();

    if (crashPlayer) {
      player.isCrashed = true;
      _fx.spawnCrashBurst(player.xUnits, player.yUnits);
    }
    _triggerShake(intensityPx: 7.5, duration: 0.28);
    _publishHud();
  }

  void _clearDwellState() {
    _dwellingTrack = null;
    _dwellingItemIndex = null;
    _dwellingSpan = null;
    _dwellTimer = 0.0;
  }

  void _triggerShake({required double intensityPx, required double duration}) {
    _shakeIntensityPx = intensityPx;
    _shakeDuration = duration;
    _shakeTimer = duration;
  }

  @override
  void render(Canvas canvas) {
    if (_shakeTimer > 0 && _shakeDuration > 0) {
      final decay = (_shakeTimer / _shakeDuration).clamp(0.0, 1.0);
      final dx = (_rng.nextDouble() * 2 - 1) * _shakeIntensityPx * decay;
      final dy = (_rng.nextDouble() * 2 - 1) * _shakeIntensityPx * decay;
      canvas.save();
      canvas.translate(dx, dy);
      super.render(canvas);
      canvas.restore();
    } else {
      super.render(canvas);
    }
  }

  void _publishHud() {
    final totalTracks = _tracksByLane.length;
    final remainingCols =
        _tracksByLane.values.where((t) => !t.isLineComplete).length;
    final filledSlots = _tracksByLane.values
        .fold<int>(0, (sum, t) => sum + t.filledTargetSlots);
    final totalSlots = _tracksByLane.values
        .fold<int>(0, (sum, t) => sum + t.totalTargetSlots);

    final lvl = currentLevel;
    hudNotifier.value = FastrisHudSnapshot(
      levelNumber: lvl.levelNumber,
      totalLevels: LevelsCatalog.all.length,
      levelTitle: lvl.title,
      levelSubtitle: lvl.subtitle,
      columnsRemaining: remainingCols,
      totalTrackColumns: totalTracks,
      slotsFilled: filledSlots,
      totalSlots: totalSlots,
      lives: _lives,
      maxLives: GameConfig.maxLives,
      controlMode: _controlMode,
      phase: _phase,
      isMuted: audio.isMuted,
      failReason: _failReason,
      isAlignedInTargetSlot: _dwellingTrack != null,
    );
  }
}
