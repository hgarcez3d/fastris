import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../game/fastris_game.dart';
import '../game/game_config.dart';

/// Splashy 2D flat-vector arena background:
/// - Soft sky-slate 2D backdrop gradient
/// - Crisp bright safe corridors between moving columns
/// - Animated "Main Road" central highway with glowing amber rails & Spawn Pad
class ArenaBackgroundComponent extends Component
    with HasGameReference<FastrisGame> {
  double _time = 0.0;

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    final m = game.metrics;
    if (m.pixelsPerUnit <= 0) return;

    final fullRect = Rect.fromLTWH(0, 0, m.canvasWidth, m.canvasHeight);

    // 1. Warm KIKITRIS cream-to-sky 2D backdrop
    canvas.drawRect(
      fullRect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, m.canvasHeight),
          const [Color(0xFFFDF8EE), Color(0xFFF5ECDC)],
        ),
    );

    // Outer side gutters in subtle vintage sky-cream
    final marginPaint = Paint()..color = const Color(0xFFEAE1CF);
    if (m.boardLeftPx > 0) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, m.boardLeftPx, m.canvasHeight),
        marginPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(
          m.boardRightPx,
          0,
          m.canvasWidth - m.boardRightPx,
          m.canvasHeight,
        ),
        marginPaint,
      );
    }

    // 2. Render lanes: Safe Corridors, Moving Track channels, and Main Road
    for (final lane in game.lanes) {
      final leftPx = m.toScreenX(lane.xLeftUnits);
      final widthPx = lane.widthUnits * m.pixelsPerUnit;
      final laneRect = Rect.fromLTWH(leftPx, 0, widthPx, m.canvasHeight);

      if (lane.kind == BoardLaneKind.safeCorridor) {
        canvas.drawRect(
          laneRect,
          Paint()..color = GameConfig.corridorTint,
        );
        // Subtle warm stitch/stripe guide down the cream dress corridor!
        final cx = laneRect.center.dx;
        final dotPaint = Paint()
          ..color = const Color(0xFFD6C7AE).withValues(alpha: 0.55)
          ..strokeWidth = 1.2;
        for (double y = 12; y < m.canvasHeight; y += 18) {
          canvas.drawLine(Offset(cx, y), Offset(cx, y + 5), dotPaint);
        }
      } else if (lane.kind == BoardLaneKind.centerStart) {
        // Splashy 2D "Main Road" central safe zone
        canvas.drawRect(
          laneRect,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(laneRect.left, 0),
              Offset(laneRect.right, 0),
              const [
                Color(0xFFFFF3E0),
                Color(0xFFFFFAF2),
                Color(0xFFFFF3E0),
              ],
              const [0.0, 0.5, 1.0],
            ),
        );

        // Animated scrolling center road dashes
        final roadCx = laneRect.center.dx;
        final dashOffset = (_time * 28.0) % 24.0;
        final dashPaint = Paint()
          ..color = GameConfig.playerOrange.withValues(alpha: 0.22)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        for (double y = -24 + dashOffset; y < m.canvasHeight; y += 24) {
          canvas.drawLine(Offset(roadCx, y), Offset(roadCx, y + 10), dashPaint);
        }

        // Crisp glowing side rails on Main Road
        final railGlow = Paint()
          ..color = GameConfig.playerOrange.withValues(alpha: 0.16)
          ..strokeWidth = 5.0;
        final railLine = Paint()
          ..color = GameConfig.playerOrange.withValues(alpha: 0.55)
          ..strokeWidth = 1.6;
        canvas.drawLine(
          Offset(laneRect.left, 0),
          Offset(laneRect.left, m.canvasHeight),
          railGlow,
        );
        canvas.drawLine(
          Offset(laneRect.right, 0),
          Offset(laneRect.right, m.canvasHeight),
          railGlow,
        );
        canvas.drawLine(
          Offset(laneRect.left, 0),
          Offset(laneRect.left, m.canvasHeight),
          railLine,
        );
        canvas.drawLine(
          Offset(laneRect.right, 0),
          Offset(laneRect.right, m.canvasHeight),
          railLine,
        );
      } else {
        // Moving track recessed warm-sand channel
        canvas.drawRect(
          laneRect,
          Paint()..color = const Color(0xFFF3EBD9),
        );
      }
    }

    // 3. Subtle horizontal 1.0-unit reference grid lines
    final gridPaint = Paint()
      ..color = GameConfig.gridLineColor
      ..strokeWidth = 0.9;
    final centerYUnits = m.arenaHeightUnits * 0.5;
    final firstGridY = (centerYUnits - centerYUnits.ceil()) - 0.5;
    for (double yU = firstGridY; yU <= m.arenaHeightUnits; yU += 1.0) {
      if (yU < 0) continue;
      final py = m.toScreenY(yU);
      canvas.drawLine(
        Offset(m.boardLeftPx, py),
        Offset(m.boardRightPx, py),
        gridPaint,
      );
    }

    // 4. Splashy 2D Main Road Spawn Pad (User Start Point)
    final centerLane = game.centerStartLane;
    final spawnCenter = Offset(
      m.toScreenX(centerLane.xCenterUnits),
      m.toScreenY(centerYUnits),
    );
    final pulse = 0.5 + 0.5 * math.sin(_time * 3.8);
    final outerSize = m.pixelsPerUnit * (1.06 + 0.08 * pulse);
    final innerSize = m.pixelsPerUnit * 0.90;

    // Outer breathing halo
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: spawnCenter, width: outerSize, height: outerSize),
        Radius.circular(m.pixelsPerUnit * 0.16),
      ),
      Paint()
        ..color = GameConfig.playerOrange.withValues(alpha: 0.14 + 0.10 * pulse),
    );

    // Crisp Spawn Pad frame
    final padRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: spawnCenter, width: innerSize, height: innerSize),
      Radius.circular(m.pixelsPerUnit * 0.12),
    );
    canvas.drawRRect(
      padRRect,
      Paint()
        ..color = GameConfig.playerOrange.withValues(alpha: 0.50 + 0.25 * pulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Rotating inner diamond emblem
    canvas.save();
    canvas.translate(spawnCenter.dx, spawnCenter.dy);
    canvas.rotate(_time * 1.1);
    final d = m.pixelsPerUnit * 0.16;
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: d, height: d),
      Paint()..color = GameConfig.playerOrange.withValues(alpha: 0.35),
    );
    canvas.restore();
  }
}
