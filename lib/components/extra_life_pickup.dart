import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../game/fastris_game.dart';
import '../game/game_config.dart';

/// Splashy 2D Emerald-Green Extra Life Square (`+1 ♥`) that spawns periodically
/// inside reachable Safe Corridors!
class ExtraLifePickupComponent extends Component
    with HasGameReference<FastrisGame> {
  ExtraLifePickupComponent({
    required this.xUnits,
    required this.baseYUnits,
    this.maxLifetime = GameConfig.extraLifeLifetimeSeconds,
  }) : remainingLife = maxLifetime;

  final double xUnits;
  final double baseYUnits;
  final double maxLifetime;
  double remainingLife;

  double _time = 0.0;
  bool collected = false;

  double get currentYUnits => baseYUnits + math.sin(_time * 4.2) * 0.14;

  Rect get pickupBoundsUnits => Rect.fromCenter(
        center: Offset(xUnits, currentYUnits),
        width: 0.86,
        height: 0.86,
      );

  @override
  void update(double dt) {
    super.update(dt);
    if (!game.isPlaying) return;

    _time += dt;
    remainingLife -= dt;
    if (remainingLife <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final m = game.metrics;
    if (m.pixelsPerUnit <= 0 || collected) return;

    // Blink rapidly during final 2.2 seconds before vanishing
    if (remainingLife < 2.2 && (math.sin(_time * 22.0) < -0.25)) {
      return;
    }

    final ppu = m.pixelsPerUnit;
    final pulse = 0.5 + 0.5 * math.sin(_time * 6.0);
    final popIn = ((maxLifetime - remainingLife) / 0.25).clamp(0.0, 1.0);
    final scale = (0.82 + 0.08 * pulse) * popIn;

    final center = Offset(m.toScreenX(xUnits), m.toScreenY(currentYUnits));
    final sizePx = ppu * scale;
    final rect = Rect.fromCenter(center: center, width: sizePx, height: sizePx);

    // 1. Breathing emerald outer aura
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.inflate(ppu * (0.10 + 0.05 * pulse)),
        Radius.circular(ppu * 0.20),
      ),
      Paint()
        ..color =
            GameConfig.extraLifeGreen.withValues(alpha: 0.24 + 0.14 * pulse),
    );

    final radius = Radius.circular(ppu * 0.16);
    final rrect = RRect.fromRectAndRadius(rect, radius);

    // 2. Bottom 2D bevel lip
    canvas.drawRRect(
      rrect,
      Paint()..color = GameConfig.extraLifeGreenDark,
    );

    // 3. Glossy emerald 2D gradient face
    final face = Rect.fromLTWH(
      rect.left,
      rect.top,
      rect.width,
      math.max(1.0, rect.height - 2.4),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(face, radius),
      Paint()
        ..shader = ui.Gradient.linear(
          face.topLeft,
          face.bottomRight,
          const [
            GameConfig.extraLifeGreenLight,
            GameConfig.extraLifeGreen,
          ],
        ),
    );

    // 4. Top glossy shine bar
    if (face.width > 10) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            face.left + 3.0,
            face.top + 2.0,
            face.width - 6.0,
            math.max(2.0, face.height * 0.15),
          ),
          const Radius.circular(3),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.42),
      );
    }

    // 5. Crisp 2D white Heart icon in the center
    _draw2DHeart(canvas, Offset(face.center.dx, face.center.dy + 1.0), face.width * 0.28);
  }

  void _draw2DHeart(Canvas canvas, Offset center, double halfSize) {
    final w = halfSize;
    final h = halfSize;
    final path = Path()
      ..moveTo(center.dx, center.dy + h * 0.85)
      ..cubicTo(
        center.dx - w * 1.25,
        center.dy + h * 0.15,
        center.dx - w * 1.15,
        center.dy - h * 0.85,
        center.dx,
        center.dy - h * 0.28,
      )
      ..cubicTo(
        center.dx + w * 1.15,
        center.dy - h * 0.85,
        center.dx + w * 1.25,
        center.dy + h * 0.15,
        center.dx,
        center.dy + h * 0.85,
      )
      ..close();

    canvas.drawPath(path, Paint()..color = Colors.white);
  }
}
