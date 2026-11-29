import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game/fastris_game.dart';
import '../game/game_state.dart';
import 'control_pad.dart';
import 'game_overlays.dart';
import 'hud_bar.dart';

/// Main responsive portrait (9:16) host screen for **Fastris**.
class FastrisScreen extends StatefulWidget {
  const FastrisScreen({super.key});

  @override
  State<FastrisScreen> createState() => _FastrisScreenState();
}

class _FastrisScreenState extends State<FastrisScreen> {
  late final FastrisGame _game;
  final FocusNode _rootFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _game = FastrisGame();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _rootFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _rootFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        _game.audio.onUserGestureUnlock();
        if (!_rootFocusNode.hasFocus) {
          _rootFocusNode.requestFocus();
        }
      },
      child: Focus(
        focusNode: _rootFocusNode,
        autofocus: true,
        onKeyEvent: (_, event) => _game.handleFlutterKeyEvent(event),
        child: Scaffold(
          backgroundColor: const Color(0xFF0B1120),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWideScreen =
                    constraints.maxWidth > constraints.maxHeight * 0.68;

                Widget portraitFrame =
                    ValueListenableBuilder<FastrisHudSnapshot>(
                  valueListenable: _game.hudNotifier,
                  builder: (context, snapshot, _) {
                    return Column(
                      children: [
                        // 1. Top Mobile HUD
                        FastrisHudBar(
                          snapshot: snapshot,
                          onToggleControlMode: () {
                            _game.toggleControlMode();
                            _rootFocusNode.requestFocus();
                          },
                          onToggleMute: () {
                            _game.toggleMute();
                            _rootFocusNode.requestFocus();
                          },
                          onRestart: () {
                            _game.restartLevel();
                            _rootFocusNode.requestFocus();
                          },
                          onSelectLevel: (idx) {
                            _game.loadLevel(idx);
                            _rootFocusNode.requestFocus();
                          },
                        ),

                        // 2. Flame Playfield Arena — Direct 1:1 Drag ALWAYS active!
                        Expanded(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _rootFocusNode.requestFocus(),
                                onPanStart: (_) {
                                  _rootFocusNode.requestFocus();
                                  _game.onDragStart();
                                },
                                onPanUpdate: (d) =>
                                    _game.onDragUpdatePixels(d.delta),
                                onPanEnd: (_) => _game.onDragEnd(),
                                onPanCancel: () => _game.onDragEnd(),
                                child: GameWidget(
                                  game: _game,
                                ),
                              ),
                              FastrisStatusOverlay(
                                snapshot: snapshot,
                                onRetry: () {
                                  _game.restartLevel();
                                  _rootFocusNode.requestFocus();
                                },
                                onNextLevel: () {
                                  _game.nextLevel();
                                  _rootFocusNode.requestFocus();
                                },
                              ),
                            ],
                          ),
                        ),

                        // 3. Switchable Bottom Control Deck (4-Way Hold D-Pad vs Trackpad)
                        FastrisControlPad(
                          game: _game,
                          snapshot: snapshot,
                        ),
                      ],
                    );
                  },
                );

                if (!isWideScreen) {
                  return portraitFrame;
                }

                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: AspectRatio(
                      aspectRatio: 9 / 16,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: const Color(0xFF334155),
                            width: 3,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x66000000),
                              blurRadius: 32,
                              offset: Offset(0, 14),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: portraitFrame,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
