import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../game/fastris_game.dart';
import '../game/game_config.dart';

class _TrailNode {
  _TrailNode(this.xUnits, this.yUnits, this.life);
  final double xUnits;
  final double yUnits;
  double life;
}

/// Splashy 2D Hero Orange Player Square with motion afterimages, outer neon
/// aura, glossy 2D tile bevels, and micro-bounce squash-and-stretch!
class PlayerBlockComponent extends Component
    with HasGameReference<FastrisGame> {
  double xUnits = 0.5;
  double yUnits = 5.0;

  double? _stepTargetX;
  double? _stepTargetY;

  double heldHorizontalInput = 0.0;
  double heldVerticalInput = 0.0;

  double spawnFlashTimer = 0.0;
  double shieldTimer = 0.0;
  double wallBumpTimer = 0.0;
  double wallBumpDirection = 0.0;
  bool _wasBlockedHorizontally = false;
  bool isCrashed = false;

  double _animTime = 0.0;
  double _prevX = 0.5;
  double _prevY = 5.0;
  double _trailSampleCooldown = 0.0;
  final List<_TrailNode> _trail = [];

  void resetToCenterSpawn({
    required BoardLane centerLane,
    required double arenaHeightUnits,
    bool withFlash = true,
    double grantShieldSeconds = 0.0,
  }) {
    xUnits = centerLane.xCenterUnits;
    yUnits = arenaHeightUnits > 1.0 ? arenaHeightUnits * 0.5 : 6.0;
    _prevX = xUnits;
    _prevY = yUnits;
    _trail.clear();
    _stepTargetX = null;
    _stepTargetY = null;
    heldHorizontalInput = 0.0;
    heldVerticalInput = 0.0;
    isCrashed = false;
    wallBumpTimer = 0.0;
    _wasBlockedHorizontally = false;
    shieldTimer = grantShieldSeconds;
    if (withFlash) {
      spawnFlashTimer = GameConfig.spawnFlashSeconds;
    }
  }

  void stepHorizontal(int deltaLanes) {
    if (!game.isPlaying || game.lanes.isEmpty) return;

    final currentLaneIdx = game.findLaneIndexAtX(_stepTargetX ?? xUnits);
    final nextIdx =
        (currentLaneIdx + deltaLanes).clamp(0, game.lanes.length - 1);
    if (nextIdx == currentLaneIdx) return;

    if (game.isLaneCompletedWall(nextIdx)) {
      wallBumpTimer = 0.18;
      wallBumpDirection = deltaLanes.toDouble();
      game.audio.playWallBump();
      return;
    }

    _stepTargetX = game.lanes[nextIdx].xCenterUnits;
    game.audio.playStep();
  }

  void stepVertical(double deltaUnits) {
    if (!game.isPlaying) return;
    final base = _stepTargetY ?? yUnits;
    _stepTargetY = _clampY(base + deltaUnits);
    game.audio.playStep();
  }

  void applyRelativeDragDelta(double dxUnits, double dyUnits) {
    if (!game.isPlaying) return;
    _stepTargetX = null;
    _stepTargetY = null;

    final maxBoardX = math.max(0.5, game.totalBoardWidthUnits - 0.5);
    final desiredX = (xUnits + dxUnits).clamp(0.5, maxBoardX);
    xUnits = game.clampHorizontalAgainstLockedWalls(
      fromXUnits: xUnits,
      toXUnits: desiredX,
    );

    yUnits = _clampY(yUnits + dyUnits);
  }

  void moveDirectlyTowardBoardUnits(double targetXUnits, double targetYUnits) {
    if (!game.isPlaying) return;
    _stepTargetX = null;
    _stepTargetY = null;

    final maxBoardX = math.max(0.5, game.totalBoardWidthUnits - 0.5);
    final clampedTargetX = targetXUnits.clamp(0.5, maxBoardX);
    xUnits = game.clampHorizontalAgainstLockedWalls(
      fromXUnits: xUnits,
      toXUnits: clampedTargetX,
    );
    yUnits = _clampY(targetYUnits);
  }

  double _clampY(double value) {
    final maxH = math.max(1.2, game.metrics.arenaHeightUnits);
    return value.clamp(0.5, maxH - 0.5);
  }

  Rect get hitboxUnits {
    const halfW =
        GameConfig.unitSize * GameConfig.playerHorizontalHitboxScale * 0.5;
    const halfH = GameConfig.unitSize * GameConfig.playerHitboxScale * 0.5;
    return Rect.fromLTRB(
      xUnits - halfW,
      yUnits - halfH,
      xUnits + halfW,
      yUnits + halfH,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;

    if (spawnFlashTimer > 0) {
      spawnFlashTimer = math.max(0.0, spawnFlashTimer - dt);
    }
    if (shieldTimer > 0) {
      shieldTimer = math.max(0.0, shieldTimer - dt);
    }
    if (wallBumpTimer > 0) {
      wallBumpTimer = math.max(0.0, wallBumpTimer - dt);
    }

    // Update motion trail ghosts
    for (int i = _trail.length - 1; i >= 0; i--) {
      _trail[i].life -= dt;
      if (_trail[i].life <= 0) {
        _trail.removeAt(i);
      }
    }

    if (!game.isPlaying || game.lanes.isEmpty) return;

    _prevX = xUnits;
    _prevY = yUnits;

    if (!game.isActivelyDragging) {
      if (heldHorizontalInput.abs() > 0.01) {
        _stepTargetX = null;
        final desiredX =
            xUnits + heldHorizontalInput * GameConfig.horizontalHoldSpeed * dt;
        final clampedX = game.clampHorizontalAgainstLockedWalls(
          fromXUnits: xUnits,
          toXUnits: desiredX,
        );
        final isBlockedNow = (clampedX - desiredX).abs() > 0.005;
        if (isBlockedNow && !_wasBlockedHorizontally) {
          _wasBlockedHorizontally = true;
          wallBumpTimer = 0.14;
          wallBumpDirection = heldHorizontalInput.sign;
          game.audio.playWallBump();
        } else if (!isBlockedNow) {
          _wasBlockedHorizontally = false;
        }
        xUnits = clampedX;
      } else {
        _wasBlockedHorizontally = false;
        if (_stepTargetX != null) {
          final diffX = _stepTargetX! - xUnits;
          if (diffX.abs() < 0.005) {
            xUnits = _stepTargetX!;
            _stepTargetX = null;
          } else {
            final t =
                (GameConfig.stepHorizontalLerpSpeed * dt).clamp(0.0, 1.0);
            final nextX = xUnits + diffX * t;
            xUnits = game.clampHorizontalAgainstLockedWalls(
              fromXUnits: xUnits,
              toXUnits: nextX,
            );
          }
        }
      }

      if (heldVerticalInput.abs() > 0.01) {
        _stepTargetY = null;
        yUnits = _clampY(
          yUnits + heldVerticalInput * GameConfig.verticalHoldSpeed * dt,
        );
      } else if (_stepTargetY != null) {
        final diffY = _stepTargetY! - yUnits;
        if (diffY.abs() < 0.006) {
          yUnits = _stepTargetY!;
          _stepTargetY = null;
        } else {
          final t = (18.0 * dt).clamp(0.0, 1.0);
          yUnits = _clampY(yUnits + diffY * t);
        }
      } else {
        yUnits = _clampY(yUnits);
      }
    }

    // Spawn 2D afterimage trail square when dashing across the board
    _trailSampleCooldown -= dt;
    final movedDist =
        math.sqrt(math.pow(xUnits - _prevX, 2) + math.pow(yUnits - _prevY, 2));
    if (movedDist > 0.025 && _trailSampleCooldown <= 0) {
      _trail.add(_TrailNode(_prevX, _prevY, 0.18));
      if (_trail.length > 7) _trail.removeAt(0);
      _trailSampleCooldown = 0.022;
    }
  }

  @override
  void render(Canvas canvas) {
    final m = game.metrics;
    if (m.pixelsPerUnit <= 0) return;

    final ppu = m.pixelsPerUnit;

    // 1. Render 2D motion afterimage ghosts behind the player
    for (final node in _trail) {
      final t = (node.life / 0.18).clamp(0.0, 1.0);
      final ghostSize = ppu * (0.62 + 0.28 * t);
      final ghostRect = Rect.fromCenter(
        center: Offset(m.toScreenX(node.xUnits), m.toScreenY(node.yUnits)),
        width: ghostSize,
        height: ghostSize,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(ghostRect, Radius.circular(ppu * 0.12)),
        Paint()
          ..color = GameConfig.playerOrange.withValues(alpha: 0.26 * t),
      );
    }

    double bumpOffsetPx = 0.0;
    if (wallBumpTimer > 0) {
      final t = wallBumpTimer / 0.18;
      bumpOffsetPx =
          math.sin(t * math.pi * 2.0) * wallBumpDirection * ppu * 0.10;
    }

    // Subtle 2D squash & stretch based on velocity + spawn pop-in
    final vx = (xUnits - _prevX).abs();
    final vy = (yUnits - _prevY).abs();
    double scaleX = 1.0 + (vx * 1.4).clamp(0.0, 0.12) - (vy * 0.7).clamp(0.0, 0.06);
    double scaleY = 1.0 + (vy * 1.4).clamp(0.0, 0.12) - (vx * 0.7).clamp(0.0, 0.06);

    if (spawnFlashTimer > 0) {
      final t = spawnFlashTimer / GameConfig.spawnFlashSeconds;
      final pop = 1.0 + 0.24 * math.sin(t * math.pi);
      scaleX *= pop;
      scaleY *= pop;
    }

    final centerPx = Offset(
      m.toScreenX(xUnits) + bumpOffsetPx,
      m.toScreenY(yUnits),
    );
    final rect = Rect.fromCenter(
      center: centerPx,
      width: ppu * scaleX,
      height: ppu * scaleY,
    );

    // 2. Soft neon-amber outer aura glow
    final pulse = 0.5 + 0.5 * math.sin(_animTime * 6.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.inflate(ppu * (0.06 + 0.03 * pulse)),
        Radius.circular(ppu * 0.16),
      ),
      Paint()
        ..color = (isCrashed
                ? GameConfig.dangerHighlight
                : GameConfig.playerOrange)
            .withValues(alpha: 0.24 + 0.10 * pulse),
    );

    final tile = rect.deflate(1.0);
    final radius = Radius.circular(ppu * 0.13);
    final tileRRect = RRect.fromRectAndRadius(tile, radius);

    // 3. Bottom 2D bevel lip
    canvas.drawRRect(
      tileRRect,
      Paint()
        ..color =
            isCrashed ? const Color(0xFF991B1B) : const Color(0xFFD84315),
    );

    // 4. Glossy sunburst 2D gradient face
    final face = Rect.fromLTWH(
      tile.left,
      tile.top,
      tile.width,
      math.max(1.0, tile.height - 2.6),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(face, radius),
      Paint()
        ..shader = ui.Gradient.linear(
          face.topLeft,
          face.bottomRight,
          isCrashed
              ? const [Color(0xFFF87171), Color(0xFFDC2626)]
              : const [Color(0xFFFFCA28), Color(0xFFFF8F00), Color(0xFFF57C00)],
          isCrashed ? null : const [0.0, 0.55, 1.0],
        ),
    );

    // 5. Top glossy 2D shine pill + crisp center hero core square
    if (face.width > 10 && face.height > 10) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            face.left + 3.2,
            face.top + 2.4,
            face.width - 6.4,
            math.max(2.2, face.height * 0.16),
          ),
          const Radius.circular(3),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.45),
      );

      final coreSize = face.width * 0.30;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: face.center, width: coreSize, height: coreSize),
          Radius.circular(ppu * 0.05),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.75),
      );
    }

    if (spawnFlashTimer > 0) {
      final alpha =
          (spawnFlashTimer / GameConfig.spawnFlashSeconds).clamp(0.0, 1.0);
      canvas.drawRRect(
        tileRRect,
        Paint()..color = Colors.white.withValues(alpha: 0.72 * alpha),
      );
    }

    // Pulsing 2D cyan-emerald protective shield ring after losing a life
    if (shieldTimer > 0) {
      final sPulse = 0.5 + 0.5 * math.sin(_animTime * 16.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.inflate(ppu * 0.14),
          Radius.circular(ppu * 0.22),
        ),
        Paint()
          ..color = const Color(0xFF38BDF8).withValues(alpha: 0.45 + 0.35 * sPulse)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }
  }
}
