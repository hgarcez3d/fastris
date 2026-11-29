import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../game/fastris_game.dart';
import '../game/game_config.dart';
import '../levels/level_definition.dart';

class RuntimeBeltItem {
  RuntimeBeltItem({
    required this.index,
    required this.kind,
    required this.heightUnits,
  });

  final int index;
  final TrackSegmentKind kind;
  final double heightUnits;
  bool isFilled = false;

  /// Pop-in flash timer when an orange brick snaps into this slot!
  double justFilledFlash = 0.0;

  bool get isUnfilledSpace => kind == TrackSegmentKind.emptySlot && !isFilled;

  bool get isSolidBrick =>
      kind == TrackSegmentKind.solidBrick ||
      (kind == TrackSegmentKind.emptySlot && isFilled);
}

class VisibleBeltItemSpan {
  const VisibleBeltItemSpan({
    required this.item,
    required this.topUnits,
    required this.bottomUnits,
  });

  final RuntimeBeltItem item;
  final double topUnits;
  final double bottomUnits;

  double get centerUnits => (topUnits + bottomUnits) * 0.5;
  double get heightUnits => bottomUnits - topUnits;
}

class ContiguousOpenRun {
  const ContiguousOpenRun({
    required this.topUnits,
    required this.bottomUnits,
    required this.slotSpans,
  });

  final double topUnits;
  final double bottomUnits;
  final List<VisibleBeltItemSpan> slotSpans;

  double get heightUnits => bottomUnits - topUnits;

  VisibleBeltItemSpan closestSlotTo(double yUnits) {
    VisibleBeltItemSpan best = slotSpans.first;
    double bestDist = (yUnits - best.centerUnits).abs();
    for (int i = 1; i < slotSpans.length; i++) {
      final d = (yUnits - slotSpans[i].centerUnits).abs();
      if (d < bestDist) {
        bestDist = d;
        best = slotSpans[i];
      }
    }
    return best;
  }
}

/// Splashy 2D moving conveyor column with glossy multi-tone 2D vector bricks,
/// pulsing target brackets on empty spaces, and glowing Straight-Line fusion!
class ConveyorTrackComponent extends Component
    with HasGameReference<FastrisGame> {
  ConveyorTrackComponent({
    required this.laneIndex,
    required this.xLeftUnits,
    required this.widthUnits,
    required this.isLeftSide,
    required this.definition,
  }) : items = _expandSpecs(definition.segments) {
    _patternHeight = items.fold(0.0, (s, item) => s + item.heightUnits);
    scrollOffset = _normalizeOffset(definition.initialPhaseOffset);
  }

  static List<RuntimeBeltItem> _expandSpecs(List<TrackSegmentSpec> specs) {
    final result = <RuntimeBeltItem>[];
    int idx = 0;
    for (final spec in specs) {
      if (spec.kind == TrackSegmentKind.fakeGap) {
        result.add(
          RuntimeBeltItem(
            index: idx++,
            kind: TrackSegmentKind.fakeGap,
            heightUnits: spec.heightUnits,
          ),
        );
      } else {
        for (int c = 0; c < spec.count; c++) {
          result.add(
            RuntimeBeltItem(
              index: idx++,
              kind: spec.kind,
              heightUnits: 1.0,
            ),
          );
        }
      }
    }
    return result;
  }

  final int laneIndex;
  final double xLeftUnits;
  final double widthUnits;
  final bool isLeftSide;
  final TrackDefinition definition;
  final List<RuntimeBeltItem> items;

  late final double _patternHeight;
  double scrollOffset = 0.0;

  bool isPreFusing = false;
  double _preFuseTimer = 0.0;

  bool isLocked = false;
  double lockFlashTimer = 0.0;

  void Function(ConveyorTrackComponent track)? onLineFused;

  bool isTrappedHighlight = false;
  int? highlightedCrashItemIndex;

  int? activeDwellItemIndex;
  double activeDwellProgress = 0.0;

  double _pulseTime = 0.0;

  double get xRightUnits => xLeftUnits + widthUnits;
  double get xCenterUnits => xLeftUnits + widthUnits * 0.5;
  bool get isLineComplete => isPreFusing || isLocked;

  int get totalTargetSlots =>
      items.where((i) => i.kind == TrackSegmentKind.emptySlot).length;

  int get filledTargetSlots => items
      .where((i) => i.kind == TrackSegmentKind.emptySlot && i.isFilled)
      .length;

  int get remainingTargetSlots => totalTargetSlots - filledTargetSlots;

  double _normalizeOffset(double value) {
    if (_patternHeight <= 0) return 0.0;
    return ((value % _patternHeight) + _patternHeight) % _patternHeight;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _pulseTime += dt;

    for (final item in items) {
      if (item.justFilledFlash > 0) {
        item.justFilledFlash = math.max(0.0, item.justFilledFlash - dt);
      }
    }

    if (lockFlashTimer > 0) {
      lockFlashTimer = math.max(0.0, lockFlashTimer - dt);
    }

    if (isPreFusing) {
      _preFuseTimer -= dt;
      if (_preFuseTimer <= 0) {
        isPreFusing = false;
        isLocked = true;
        lockFlashTimer = GameConfig.lockWallFlashSeconds;
        onLineFused?.call(this);
      }
      return;
    }

    if (!isLocked && game.isPlaying) {
      final delta =
          definition.direction.sign * definition.speedUnitsPerSec * dt;
      scrollOffset = _normalizeOffset(scrollOffset + delta);
    }
  }

  Iterable<VisibleBeltItemSpan> visibleSpans({
    required double minYUnits,
    required double maxYUnits,
  }) sync* {
    if (_patternHeight <= 0) return;

    double cycleStart = scrollOffset - _patternHeight;
    while (cycleStart > minYUnits - _patternHeight) {
      cycleStart -= _patternHeight;
    }

    while (cycleStart < maxYUnits + _patternHeight) {
      double cursor = cycleStart;
      for (final item in items) {
        final top = cursor;
        final bottom = cursor + item.heightUnits;
        if (bottom >= minYUnits && top <= maxYUnits) {
          yield VisibleBeltItemSpan(
            item: item,
            topUnits: top,
            bottomUnits: bottom,
          );
        }
        cursor = bottom;
      }
      cycleStart += _patternHeight;
    }
  }

  List<ContiguousOpenRun> openRunsInRange({
    required double minYUnits,
    required double maxYUnits,
  }) {
    final spans =
        visibleSpans(minYUnits: minYUnits, maxYUnits: maxYUnits).toList();
    final runs = <ContiguousOpenRun>[];
    List<VisibleBeltItemSpan> acc = [];

    void flush() {
      if (acc.isEmpty) return;
      runs.add(
        ContiguousOpenRun(
          topUnits: acc.first.topUnits,
          bottomUnits: acc.last.bottomUnits,
          slotSpans: List<VisibleBeltItemSpan>.from(acc),
        ),
      );
      acc = [];
    }

    for (final span in spans) {
      if (span.item.isUnfilledSpace) {
        if (acc.isNotEmpty &&
            (span.topUnits - acc.last.bottomUnits).abs() > 0.02) {
          flush();
        }
        acc.add(span);
      } else {
        flush();
      }
    }
    flush();
    return runs;
  }

  bool fillSpaceWithBrick(RuntimeBeltItem item) {
    if (!item.isUnfilledSpace) return false;

    item.isFilled = true;
    item.justFilledFlash = 0.30;
    activeDwellItemIndex = null;
    activeDwellProgress = 0.0;

    if (remainingTargetSlots == 0 && !isLineComplete) {
      isPreFusing = true;
      _preFuseTimer = GameConfig.linePreFuseShowSeconds;
      return true;
    }
    return false;
  }

  /// Re-opens one filled brick slot when the player spends an Extra Life to
  /// escape an accidental Inside-Out Wall Trap!
  void reopenOneSlotForRescue() {
    isLocked = false;
    isPreFusing = false;
    lockFlashTimer = 0.0;
    for (final item in items) {
      if (item.kind == TrackSegmentKind.emptySlot && item.isFilled) {
        item.isFilled = false;
        break;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final m = game.metrics;
    if (m.pixelsPerUnit <= 0) return;

    final colLeft = m.toScreenX(xLeftUnits);
    final colWidth = widthUnits * m.pixelsPerUnit;
    final colRect = Rect.fromLTWH(colLeft, 0, colWidth, m.canvasHeight);

    canvas.save();
    canvas.clipRect(colRect);

    if (isLocked) {
      _renderSolidStraightLine(canvas, colRect, m.pixelsPerUnit);
    } else {
      _renderScrollingBricks(canvas, colLeft, colWidth, m);

      if (isPreFusing) {
        final t = (1.0 - _preFuseTimer / GameConfig.linePreFuseShowSeconds)
            .clamp(0.0, 1.0);
        canvas.drawRect(
          colRect,
          Paint()
            ..color = const Color(0xFFFFD54F).withValues(alpha: 0.42 * t),
        );
      }
    }

    if (isTrappedHighlight) {
      _renderTrappedOverlay(canvas, colRect);
    }

    canvas.restore();

    if (!isLineComplete && totalTargetSlots > 0) {
      _renderRemainingSpacesBadge(canvas, colLeft, colWidth);
    }
  }

  void _renderSolidStraightLine(Canvas canvas, Rect colRect, double ppu) {
    // Sleek 2D deep indigo-obsidian straight line pillar
    canvas.drawRect(
      colRect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(colRect.left, 0),
          Offset(colRect.right, 0),
          const [
            Color(0xFF0F172A),
            Color(0xFF1E293B),
            Color(0xFF0F172A),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    // Subtle geometric unit ribs along the locked straight line
    final ribPaint = Paint()
      ..color = const Color(0xFF334155).withValues(alpha: 0.55)
      ..strokeWidth = 1.0;
    for (double py = ppu; py < colRect.height; py += ppu) {
      canvas.drawLine(
        Offset(colRect.left + 3, py),
        Offset(colRect.right - 3, py),
        ribPaint,
      );
    }

    // Glowing straight-line edge rail tinted in this column's theme color + gold!
    final themeTop = definition.colorTheme.topColor;
    final stripeX = isLeftSide ? colRect.right - 3.5 : colRect.left;
    canvas.drawRect(
      Rect.fromLTWH(stripeX, 0, 3.5, colRect.height),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, 0),
          Offset(0, colRect.height),
          [
            themeTop,
            const Color(0xFFFFCA28),
            themeTop,
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    // Cascading top-to-bottom energy flash wave on solidification!
    if (lockFlashTimer > 0) {
      final t =
          (lockFlashTimer / GameConfig.lockWallFlashSeconds).clamp(0.0, 1.0);
      final sweepY = (1.0 - t) * colRect.height;
      canvas.drawRect(
        colRect,
        Paint()..color = Colors.white.withValues(alpha: 0.65 * t),
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(colRect.center.dx, sweepY),
          width: colRect.width,
          height: ppu * 1.8,
        ),
        Paint()..color = const Color(0xFFFFD54F).withValues(alpha: 0.85 * t),
      );
    }
  }

  void _renderScrollingBricks(
    Canvas canvas,
    double colLeft,
    double colWidth,
    ArenaMetrics m,
  ) {
    final ppu = m.pixelsPerUnit;
    final breath = 0.5 + 0.5 * math.sin(_pulseTime * 4.5);

    // Subtle warm dress-stripe rail borders
    final railPaint = Paint()
      ..color = const Color(0xFFD8C8AE).withValues(alpha: 0.75)
      ..strokeWidth = 1.1;
    canvas.drawLine(
      Offset(colLeft, 0),
      Offset(colLeft, m.canvasHeight),
      railPaint,
    );
    canvas.drawLine(
      Offset(colLeft + colWidth, 0),
      Offset(colLeft + colWidth, m.canvasHeight),
      railPaint,
    );

    for (final span in visibleSpans(
      minYUnits: -1.5,
      maxYUnits: m.arenaHeightUnits + 1.5,
    )) {
      final item = span.item;
      final topPx = m.toScreenY(span.topUnits);
      final heightPx = span.heightUnits * ppu;
      final cellRect = Rect.fromLTWH(colLeft, topPx, colWidth, heightPx);

      if (item.kind == TrackSegmentKind.solidBrick) {
        final isCrash = highlightedCrashItemIndex == item.index;
        final theme = definition.colorTheme;
        _renderSplashy2DBrick(
          canvas,
          cellRect,
          topColor: isCrash ? const Color(0xFFF87171) : theme.topColor,
          bottomColor: isCrash ? const Color(0xFFDC2626) : theme.bottomColor,
          lipColor: isCrash ? const Color(0xFF991B1B) : theme.lipColor,
          showChevron: true,
          flashAlpha: 0.0,
        );
      } else if (item.kind == TrackSegmentKind.emptySlot) {
        if (item.isFilled) {
          final isCrash = highlightedCrashItemIndex == item.index;
          final flash = (item.justFilledFlash / 0.30).clamp(0.0, 1.0);
          _renderSplashy2DBrick(
            canvas,
            cellRect,
            topColor:
                isCrash ? const Color(0xFFF87171) : const Color(0xFFFFB74D),
            bottomColor:
                isCrash ? const Color(0xFFDC2626) : const Color(0xFFF57C00),
            lipColor:
                isCrash ? const Color(0xFF991B1B) : const Color(0xFFE65100),
            showChevron: false,
            flashAlpha: flash,
            showOrangeCoreDot: true,
          );
        } else {
          // Splashy 2D glowing empty-gap receptor with corner brackets!
          _renderEmptyGapReceptor(
            canvas,
            cellRect,
            breath: breath,
            dwellProgress:
                activeDwellItemIndex == item.index ? activeDwellProgress : 0.0,
          );
        }
      } else if (item.kind == TrackSegmentKind.fakeGap) {
        _renderEmptyGapReceptor(
          canvas,
          cellRect,
          breath: breath,
          dwellProgress: 0.0,
        );

        if (highlightedCrashItemIndex == item.index) {
          final pulse = 0.55 + 0.45 * math.sin(_pulseTime * 10.0);
          canvas.drawRect(
            cellRect,
            Paint()
              ..color =
                  GameConfig.dangerHighlight.withValues(alpha: 0.40 * pulse),
          );
          canvas.drawRect(
            cellRect.deflate(1.0),
            Paint()
              ..color = GameConfig.dangerHighlight
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.2,
          );
        }
      }
    }
  }

  void _renderSplashy2DBrick(
    Canvas canvas,
    Rect cellRect, {
    required Color topColor,
    required Color bottomColor,
    required Color lipColor,
    required bool showChevron,
    required double flashAlpha,
    bool showOrangeCoreDot = false,
  }) {
    final tile = cellRect.deflate(1.3);
    if (tile.width <= 2 || tile.height <= 2) return;

    final radius = Radius.circular(math.min(6.0, tile.width * 0.14));
    final rrect = RRect.fromRectAndRadius(tile, radius);

    // 1. Bottom 2D bevel lip
    canvas.drawRRect(rrect, Paint()..color = lipColor);

    // 2. Main 2D glossy gradient face (slightly inset at bottom for crisp 2D depth)
    final faceRect = Rect.fromLTWH(
      tile.left,
      tile.top,
      tile.width,
      math.max(1.0, tile.height - 2.4),
    );
    final faceRRect = RRect.fromRectAndRadius(faceRect, radius);
    canvas.drawRRect(
      faceRRect,
      Paint()
        ..shader = ui.Gradient.linear(
          faceRect.topLeft,
          faceRect.bottomLeft,
          [topColor, bottomColor],
        ),
    );

    // 3. Crisp 2D top specular shine strip
    if (faceRect.width > 10 && faceRect.height > 10) {
      final shineRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          faceRect.left + 3.0,
          faceRect.top + 2.2,
          faceRect.width - 6.0,
          math.max(2.0, faceRect.height * 0.15),
        ),
        const Radius.circular(3),
      );
      canvas.drawRRect(
        shineRect,
        Paint()..color = Colors.white.withValues(alpha: 0.28),
      );
    }

    // 4. Animated directional chevron or placed-brick emblem
    if (showChevron && faceRect.width >= 14) {
      final cx = faceRect.center.dx;
      final cy = faceRect.center.dy + 1.0;
      final s = faceRect.width * 0.16;
      final isUp = definition.direction == TrackDirection.up;
      final dy = isUp ? -s * 0.55 : s * 0.55;
      final chevronAlpha = 0.22 + 0.12 * math.sin(_pulseTime * 5.0);
      final path = Path()
        ..moveTo(cx - s, cy - dy)
        ..lineTo(cx, cy + dy)
        ..lineTo(cx + s, cy - dy);
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: chevronAlpha)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 1.8,
      );
    } else if (showOrangeCoreDot && faceRect.width >= 14) {
      final d = faceRect.width * 0.22;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: faceRect.center, width: d, height: d),
          const Radius.circular(2.5),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.42),
      );
    }

    if (flashAlpha > 0) {
      canvas.drawRRect(
        rrect,
        Paint()..color = Colors.white.withValues(alpha: 0.78 * flashAlpha),
      );
    }
  }

  void _renderEmptyGapReceptor(
    Canvas canvas,
    Rect cellRect, {
    required double breath,
    required double dwellProgress,
  }) {
    final inset = cellRect.deflate(2.5);
    if (inset.width <= 4 || inset.height <= 4) return;

    // Soft breathing warm glow inside the empty space
    canvas.drawRRect(
      RRect.fromRectAndRadius(inset, const Radius.circular(5)),
      Paint()
        ..color = GameConfig.playerOrange
            .withValues(alpha: 0.06 + 0.06 * breath + 0.25 * dwellProgress),
    );

    // Crisp 2D corner brackets `[ ]` framing the empty space
    final bracketLen = math.min(6.5, inset.width * 0.24);
    final l = inset.left;
    final r = inset.right;
    final t = inset.top;
    final b = inset.bottom;

    final path = Path()
      // Top-left
      ..moveTo(l, t + bracketLen)
      ..lineTo(l, t)
      ..lineTo(l + bracketLen, t)
      // Top-right
      ..moveTo(r - bracketLen, t)
      ..lineTo(r, t)
      ..lineTo(r, t + bracketLen)
      // Bottom-left
      ..moveTo(l, b - bracketLen)
      ..lineTo(l, b)
      ..lineTo(l + bracketLen, b)
      // Bottom-right
      ..moveTo(r - bracketLen, b)
      ..lineTo(r, b)
      ..lineTo(r, b - bracketLen);

    canvas.drawPath(
      path,
      Paint()
        ..color = GameConfig.playerOrange
            .withValues(alpha: 0.48 + 0.22 * breath + 0.30 * dwellProgress)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.6 + 1.8 * dwellProgress,
    );
  }

  void _renderTrappedOverlay(Canvas canvas, Rect colRect) {
    final pulse = 0.5 + 0.5 * math.sin(_pulseTime * 8.0);
    canvas.drawRect(
      colRect,
      Paint()
        ..color =
            GameConfig.dangerHighlight.withValues(alpha: 0.24 + 0.18 * pulse),
    );
    canvas.drawRect(
      colRect.deflate(1.5),
      Paint()
        ..color = GameConfig.dangerHighlight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
  }

  void _renderRemainingSpacesBadge(
    Canvas canvas,
    double colLeft,
    double colWidth,
  ) {
    final rem = remainingTargetSlots;
    final pillW = math.min(colWidth * 0.88, 26.0);
    const pillH = 15.0;
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(colLeft + colWidth * 0.5, 10.0),
        width: pillW,
        height: pillH,
      ),
      const Radius.circular(7),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = const Color(0xEE0F172A),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = GameConfig.playerOrange.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: '$rem',
        style: const TextStyle(
          color: Color(0xFFFFCA28),
          fontSize: 9.5,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        colLeft + colWidth * 0.5 - tp.width * 0.5,
        10.0 - tp.height * 0.5,
      ),
    );
  }
}
