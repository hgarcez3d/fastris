import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../game/fastris_game.dart';
import '../game/game_config.dart';

class _ConfettiParticle {
  _ConfettiParticle({
    required this.xUnits,
    required this.yUnits,
    required this.vxUnits,
    required this.vyUnits,
    required this.sizeUnits,
    required this.color,
    required this.maxLife,
    required this.spinSpeed,
  }) : life = maxLife;

  double xUnits;
  double yUnits;
  double vxUnits;
  double vyUnits;
  final double sizeUnits;
  final Color color;
  final double maxLife;
  final double spinSpeed;
  double angle = 0.0;
  double life;
}

class _RingWave {
  _RingWave({
    required this.xUnits,
    required this.yUnits,
    required this.color,
    required this.maxRadiusUnits,
    required this.maxLife,
  }) : life = maxLife;

  final double xUnits;
  final double yUnits;
  final Color color;
  final double maxRadiusUnits;
  final double maxLife;
  double life;
}

class _ReturnBeam {
  _ReturnBeam({
    required this.fromX,
    required this.fromY,
    required this.toX,
    required this.toY,
    required this.maxLife,
  }) : life = maxLife;

  final double fromX;
  final double fromY;
  final double toX;
  final double toY;
  final double maxLife;
  double life;
}

class _FloatingPopup {
  _FloatingPopup({
    required this.text,
    required this.xUnits,
    required this.yUnits,
    required this.color,
    required this.maxLife,
  }) : life = maxLife;

  final String text;
  final double xUnits;
  double yUnits;
  final Color color;
  final double maxLife;
  double life;
}

/// Splashy 2D Arcade VFX layer:
/// - Spinning 2D confetti bursts
/// - Expanding twin shockwave rings
/// - Golden-orange Return Laser Streak back to the Main Road
/// - Full-column straight-line fireworks shower
/// - Floating 2D arcade callout text (`"SNAP!"`, `"STREAK x3!"`, `"FULL LINE!!"`)
class FxParticlesComponent extends Component
    with HasGameReference<FastrisGame> {
  final List<_ConfettiParticle> _particles = [];
  final List<_RingWave> _rings = [];
  final List<_ReturnBeam> _beams = [];
  final List<_FloatingPopup> _popups = [];
  final math.Random _rng = math.Random();

  void clearAll() {
    _particles.clear();
    _rings.clear();
    _beams.clear();
    _popups.clear();
  }

  /// Splashy burst + return beam + floating callout when filling a gap!
  void spawnGapFilledCelebration({
    required double slotX,
    required double slotY,
    required double spawnX,
    required double spawnY,
    required int comboCount,
  }) {
    _beams.add(
      _ReturnBeam(
        fromX: slotX,
        fromY: slotY,
        toX: spawnX,
        toY: spawnY,
        maxLife: 0.28,
      ),
    );

    _rings.add(
      _RingWave(
        xUnits: slotX,
        yUnits: slotY,
        color: const Color(0xFFFFCA28),
        maxRadiusUnits: 1.55,
        maxLife: 0.34,
      ),
    );

    const palette = [
      Color(0xFFFFCA28),
      Color(0xFFFF8F00),
      Color(0xFF38BDF8),
      Color(0xFFFFFFFF),
    ];

    for (int i = 0; i < 18; i++) {
      final angle = (i / 18.0) * math.pi * 2 + _rng.nextDouble() * 0.35;
      final speed = 2.6 + _rng.nextDouble() * 4.2;
      _particles.add(
        _ConfettiParticle(
          xUnits: slotX,
          yUnits: slotY,
          vxUnits: math.cos(angle) * speed,
          vyUnits: math.sin(angle) * speed,
          sizeUnits: 0.13 + _rng.nextDouble() * 0.11,
          color: palette[i % palette.length],
          maxLife: 0.34 + _rng.nextDouble() * 0.18,
          spinSpeed: (_rng.nextDouble() - 0.5) * 14.0,
        ),
      );
    }

    final label = comboCount >= 3
        ? 'STREAK x$comboCount!'
        : (comboCount == 2 ? 'NICE FIT!' : 'SNAP!');
    _popups.add(
      _FloatingPopup(
        text: label,
        xUnits: slotX,
        yUnits: slotY - 0.4,
        color: const Color(0xFFFF8F00),
        maxLife: 0.72,
      ),
    );
  }

  void spawnTeleportRespawnEffect(double xUnits, double yUnits) {
    _rings.add(
      _RingWave(
        xUnits: xUnits,
        yUnits: yUnits,
        color: GameConfig.playerOrange,
        maxRadiusUnits: 1.25,
        maxLife: 0.28,
      ),
    );
  }

  /// Cascading 2D celebration along an entire column when it becomes a Straight Line!
  void spawnColumnLineLockedFireworks({
    required double colCenterX,
    required double arenaHeightUnits,
  }) {
    const colors = [
      Color(0xFFFFD54F),
      Color(0xFFFF8F00),
      Color(0xFF38BDF8),
    ];
    for (double y = 1.0; y < arenaHeightUnits; y += 1.2) {
      for (int k = 0; k < 3; k++) {
        final angle = _rng.nextDouble() * math.pi * 2;
        final speed = 1.8 + _rng.nextDouble() * 3.5;
        _particles.add(
          _ConfettiParticle(
            xUnits: colCenterX,
            yUnits: y,
            vxUnits: math.cos(angle) * speed,
            vyUnits: math.sin(angle) * speed,
            sizeUnits: 0.15,
            color: colors[(y.round() + k) % colors.length],
            maxLife: 0.48 + _rng.nextDouble() * 0.20,
            spinSpeed: 10.0,
          ),
        );
      }
    }

    _popups.add(
      _FloatingPopup(
        text: 'FULL LINE!!',
        xUnits: colCenterX,
        yUnits: arenaHeightUnits * 0.35,
        color: const Color(0xFF0284C7),
        maxLife: 0.95,
      ),
    );
  }

  void spawnCrashBurst(double xUnits, double yUnits) {
    _rings.add(
      _RingWave(
        xUnits: xUnits,
        yUnits: yUnits,
        color: GameConfig.dangerHighlight,
        maxRadiusUnits: 1.75,
        maxLife: 0.38,
      ),
    );
    for (int i = 0; i < 22; i++) {
      final angle = _rng.nextDouble() * math.pi * 2;
      final speed = 2.0 + _rng.nextDouble() * 5.4;
      _particles.add(
        _ConfettiParticle(
          xUnits: xUnits,
          yUnits: yUnits,
          vxUnits: math.cos(angle) * speed,
          vyUnits: math.sin(angle) * speed,
          sizeUnits: 0.14 + _rng.nextDouble() * 0.13,
          color: i % 3 == 0
              ? GameConfig.dangerHighlight
              : GameConfig.playerOrange,
          maxLife: 0.38 + _rng.nextDouble() * 0.22,
          spinSpeed: (_rng.nextDouble() - 0.5) * 16.0,
        ),
      );
    }
  }

  /// Emerald-gold celebration burst when grabbing a Green Extra Life Square!
  void spawnExtraLifeCollectedBurst(double xUnits, double yUnits) {
    _rings.add(
      _RingWave(
        xUnits: xUnits,
        yUnits: yUnits,
        color: GameConfig.extraLifeGreen,
        maxRadiusUnits: 1.65,
        maxLife: 0.38,
      ),
    );
    const colors = [
      GameConfig.extraLifeGreenLight,
      GameConfig.extraLifeGreen,
      Color(0xFFFFCA28),
      Color(0xFFFFFFFF),
    ];
    for (int i = 0; i < 18; i++) {
      final angle = (i / 18.0) * math.pi * 2;
      final speed = 2.5 + _rng.nextDouble() * 3.8;
      _particles.add(
        _ConfettiParticle(
          xUnits: xUnits,
          yUnits: yUnits,
          vxUnits: math.cos(angle) * speed,
          vyUnits: math.sin(angle) * speed,
          sizeUnits: 0.14,
          color: colors[i % colors.length],
          maxLife: 0.42,
          spinSpeed: 12.0,
        ),
      );
    }
    _popups.add(
      _FloatingPopup(
        text: '+1 EXTRA LIFE!',
        xUnits: xUnits,
        yUnits: yUnits - 0.4,
        color: GameConfig.extraLifeGreenDark,
        maxLife: 0.90,
      ),
    );
  }

  void spawnLifeLostPopup(
    double xUnits,
    double yUnits, {
    String label = '-1 LIFE!',
  }) {
    _popups.add(
      _FloatingPopup(
        text: label,
        xUnits: xUnits,
        yUnits: yUnits - 0.4,
        color: GameConfig.dangerHighlight,
        maxLife: 0.85,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);

    for (int i = _particles.length - 1; i >= 0; i--) {
      final p = _particles[i];
      p.life -= dt;
      if (p.life <= 0) {
        _particles.removeAt(i);
      } else {
        p.xUnits += p.vxUnits * dt;
        p.yUnits += p.vyUnits * dt;
        p.vxUnits *= 0.91;
        p.vyUnits *= 0.91;
        p.angle += p.spinSpeed * dt;
      }
    }

    for (int i = _rings.length - 1; i >= 0; i--) {
      _rings[i].life -= dt;
      if (_rings[i].life <= 0) _rings.removeAt(i);
    }

    for (int i = _beams.length - 1; i >= 0; i--) {
      _beams[i].life -= dt;
      if (_beams[i].life <= 0) _beams.removeAt(i);
    }

    for (int i = _popups.length - 1; i >= 0; i--) {
      final pop = _popups[i];
      pop.life -= dt;
      if (pop.life <= 0) {
        _popups.removeAt(i);
      } else {
        pop.yUnits -= 1.55 * dt;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final m = game.metrics;
    if (m.pixelsPerUnit <= 0) return;
    final ppu = m.pixelsPerUnit;

    // 1. Return laser streaks back to Main Road (guard non-zero length for Impeller Vulkan!)
    for (final b in _beams) {
      final alpha = (b.life / b.maxLife).clamp(0.0, 1.0);
      final p1 = Offset(m.toScreenX(b.fromX), m.toScreenY(b.fromY));
      final p2 = Offset(m.toScreenX(b.toX), m.toScreenY(b.toY));
      if ((p1 - p2).distance < 1.0) continue;
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..shader = ui.Gradient.linear(p1, p2, [
            const Color(0xFFFFCA28).withValues(alpha: 0.75 * alpha),
            GameConfig.playerOrange.withValues(alpha: 0.90 * alpha),
          ])
          ..strokeWidth = (ppu * 0.28) * alpha
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85 * alpha)
          ..strokeWidth = (ppu * 0.10) * alpha
          ..strokeCap = StrokeCap.round,
      );
    }

    // 2. Shockwave rings
    for (final r in _rings) {
      final progress = 1.0 - (r.life / r.maxLife).clamp(0.0, 1.0);
      final halfPx = r.maxRadiusUnits * progress * ppu;
      final rect = Rect.fromCenter(
        center: Offset(m.toScreenX(r.xUnits), m.toScreenY(r.yUnits)),
        width: halfPx * 2,
        height: halfPx * 2,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(ppu * 0.14)),
        Paint()
          ..color = r.color.withValues(alpha: (1.0 - progress) * 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
    }

    // 3. Spinning 2D confetti squares
    for (final p in _particles) {
      final alpha = (p.life / p.maxLife).clamp(0.0, 1.0);
      final sizePx = p.sizeUnits * ppu;
      canvas.save();
      canvas.translate(m.toScreenX(p.xUnits), m.toScreenY(p.yUnits));
      canvas.rotate(p.angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: sizePx, height: sizePx),
          const Radius.circular(2),
        ),
        Paint()..color = p.color.withValues(alpha: alpha),
      );
      canvas.restore();
    }

    // 4. Floating 2D arcade text callouts
    for (final pop in _popups) {
      final alpha = (pop.life / pop.maxLife).clamp(0.0, 1.0);
      final maxPx = math.max(44.0, m.canvasWidth - 44.0);
      final maxPy = math.max(22.0, m.canvasHeight - 22.0);
      final px = m.toScreenX(pop.xUnits).clamp(44.0, maxPx);
      final py = m.toScreenY(pop.yUnits).clamp(22.0, maxPy);

      final tp = TextPainter(
        text: TextSpan(
          text: pop.text,
          style: TextStyle(
            color: Colors.white.withValues(alpha: alpha),
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final pill = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(px, py),
          width: tp.width + 14,
          height: tp.height + 6,
        ),
        const Radius.circular(10),
      );
      canvas.drawRRect(
        pill,
        Paint()..color = pop.color.withValues(alpha: 0.92 * alpha),
      );
      tp.paint(canvas, Offset(px - tp.width * 0.5, py - tp.height * 0.5));
    }
  }
}
