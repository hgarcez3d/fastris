import 'package:material_ui/material_ui.dart';

import '../game/fastris_game.dart';
import '../game/game_config.dart';
import '../game/game_state.dart';

/// Lower-screen switchable mobile control deck:
/// 1. [ControlMode.dpadSwipe]: Responsive 4-way Tap/Hold D-Pad (+ optional Lock button)
/// 2. [ControlMode.relativeDrag]: Smooth 1:1 Relative Touch-Drag trackpad zone
class FastrisControlPad extends StatelessWidget {
  const FastrisControlPad({
    super.key,
    required this.game,
    required this.snapshot,
  });

  final FastrisGame game;
  final FastrisHudSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 136,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFFFFDF9),
        border: Border(
          top: BorderSide(color: Color(0xFFE4D6BE), width: 1.2),
        ),
      ),
      child: snapshot.controlMode == ControlMode.dpadSwipe
          ? _DpadDeck(game: game, snapshot: snapshot)
          : _RelativeDragZone(game: game),
    );
  }
}

class _DpadDeck extends StatelessWidget {
  const _DpadDeck({
    required this.game,
    required this.snapshot,
  });

  final FastrisGame game;
  final FastrisHudSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final showManualLock = GameConfig.slotFillMode == SlotFillMode.tapAction;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          // Left helper / Strategy readout
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: const Text(
                    'BUILD FULL LINES',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                      color: GameConfig.trackBlockDeep,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Flexible(
                  child: Text(
                    'Match empty spaces to form straight lines (outer first!).',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Swipe / WASD / Arrows',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Ergonomic 4-way D-Pad cluster
          SizedBox(
            width: 142,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // UP
                Positioned(
                  top: 0,
                  child: _HoldDirectionalButton(
                    icon: Icons.keyboard_arrow_up_rounded,
                    onTapStep: () => game.onStepVerticalTap(-1),
                    onHoldStart: () => game.onSetVerticalHold(-1.0),
                    onHoldEnd: () => game.onSetVerticalHold(0.0),
                  ),
                ),
                // DOWN
                Positioned(
                  bottom: 0,
                  child: _HoldDirectionalButton(
                    icon: Icons.keyboard_arrow_down_rounded,
                    onTapStep: () => game.onStepVerticalTap(1),
                    onHoldStart: () => game.onSetVerticalHold(1.0),
                    onHoldEnd: () => game.onSetVerticalHold(0.0),
                  ),
                ),
                // LEFT
                Positioned(
                  left: 0,
                  child: _HoldDirectionalButton(
                    icon: Icons.keyboard_arrow_left_rounded,
                    onTapStep: () => game.onStepHorizontal(-1),
                    onHoldStart: () => game.onSetHorizontalHold(-1.0),
                    onHoldEnd: () => game.onSetHorizontalHold(0.0),
                  ),
                ),
                // RIGHT
                Positioned(
                  right: 0,
                  child: _HoldDirectionalButton(
                    icon: Icons.keyboard_arrow_right_rounded,
                    onTapStep: () => game.onStepHorizontal(1),
                    onHoldStart: () => game.onSetHorizontalHold(1.0),
                    onHoldEnd: () => game.onSetHorizontalHold(0.0),
                  ),
                ),
                // Center indicator (or manual lock button if configured)
                if (showManualLock)
                  GestureDetector(
                    onTap: game.onActionTrigger,
                    child: Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: snapshot.isAlignedInTargetSlot
                            ? GameConfig.playerOrange
                            : const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        Icons.lock_rounded,
                        size: 16,
                        color: snapshot.isAlignedInTargetSlot
                            ? Colors.white
                            : const Color(0xFF64748B),
                      ),
                    ),
                  )
                else
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: GameConfig.playerOrange.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: GameConfig.playerOrange,
                        width: 1.4,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HoldDirectionalButton extends StatefulWidget {
  const _HoldDirectionalButton({
    required this.icon,
    required this.onTapStep,
    required this.onHoldStart,
    required this.onHoldEnd,
  });

  final IconData icon;
  final VoidCallback onTapStep;
  final VoidCallback onHoldStart;
  final VoidCallback onHoldEnd;

  @override
  State<_HoldDirectionalButton> createState() => _HoldDirectionalButtonState();
}

class _HoldDirectionalButtonState extends State<_HoldDirectionalButton> {
  int? _activePointer;
  DateTime? _downTimestamp;
  bool _pressed = false;

  void _handleDown(PointerDownEvent event) {
    if (_activePointer != null) return;
    _activePointer = event.pointer;
    _downTimestamp = DateTime.now();
    if (mounted) {
      setState(() => _pressed = true);
    }
    // Begin smooth continuous movement immediately with ZERO async Timers!
    widget.onHoldStart();
  }

  void _handleUpOrCancel(int pointerId) {
    if (_activePointer != pointerId) return;
    final startedAt = _downTimestamp;
    _activePointer = null;
    _downTimestamp = null;

    widget.onHoldEnd();

    // If it was a super quick tap (< 75ms), also snap to clean lane alignment
    if (startedAt != null &&
        DateTime.now().difference(startedAt).inMilliseconds < 75) {
      widget.onTapStep();
    }

    if (mounted) {
      setState(() => _pressed = false);
    }
  }

  @override
  void deactivate() {
    if (_activePointer != null) {
      _activePointer = null;
      _downTimestamp = null;
      widget.onHoldEnd();
    }
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _handleDown,
      onPointerUp: (e) => _handleUpOrCancel(e.pointer),
      onPointerCancel: (e) => _handleUpOrCancel(e.pointer),
      child: _PadCap(icon: widget.icon, pressed: _pressed),
    );
  }
}

class _PadCap extends StatelessWidget {
  const _PadCap({
    required this.icon,
    required this.pressed,
  });

  final IconData icon;
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 60),
      width: 44,
      height: 40,
      decoration: BoxDecoration(
        color: pressed
            ? GameConfig.trackBlockPrimary
            : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: pressed
              ? GameConfig.trackBlockDeep
              : const Color(0xFFCBD5E1),
          width: 1.3,
        ),
        boxShadow: pressed
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x140F172A),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: Icon(
        icon,
        size: 25,
        color: pressed ? Colors.white : const Color(0xFF0F172A),
      ),
    );
  }
}

class _RelativeDragZone extends StatefulWidget {
  const _RelativeDragZone({required this.game});

  final FastrisGame game;

  @override
  State<_RelativeDragZone> createState() => _RelativeDragZoneState();
}

class _RelativeDragZoneState extends State<_RelativeDragZone> {
  Offset? _touchLocalPos;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (details) {
        setState(() => _touchLocalPos = details.localPosition);
        widget.game.onDragStart();
      },
      onPanUpdate: (details) {
        setState(() => _touchLocalPos = details.localPosition);
        widget.game.onDragUpdatePixels(details.delta);
      },
      onPanEnd: (_) {
        setState(() => _touchLocalPos = null);
        widget.game.onDragEnd();
      },
      onPanCancel: () {
        setState(() => _touchLocalPos = null);
        widget.game.onDragEnd();
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _touchLocalPos != null
                ? GameConfig.playerOrange
                : const Color(0xFFCBD5E1),
            width: 1.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.infinite,
                painter: _TrackpadDotsPainter(),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.open_with_rounded,
                        size: 16,
                        color: GameConfig.playerOrangeDark
                            .withValues(alpha: 0.85),
                      ),
                      const SizedBox(width: 5),
                      const Flexible(
                        child: Text(
                          '1:1 RELATIVE DRAG ZONE',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Slide anywhere here — thumb stays off board!',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              if (_touchLocalPos != null)
                Positioned(
                  left: _touchLocalPos!.dx - 18,
                  top: _touchLocalPos!.dy - 18,
                  child: IgnorePointer(
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: GameConfig.playerOrange.withValues(alpha: 0.22),
                        border: Border.all(
                          color: GameConfig.playerOrange,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackpadDotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFD8E1EC);
    const step = 18.0;
    for (double x = 14; x < size.width; x += step) {
      for (double y = 14; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
