import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../game/fastris_game.dart';
import '../game/game_state.dart';
import 'control_pad.dart';
import 'game_overlays.dart';
import 'hud_bar.dart';

/// Main responsive portrait (9:16) host screen for **KIKITRIS**.
class FastrisScreen extends StatefulWidget {
  const FastrisScreen({super.key});

  @override
  State<FastrisScreen> createState() => _FastrisScreenState();
}

class _FastrisScreenState extends State<FastrisScreen> {
  late final FastrisGame _game;
  final FocusNode _rootFocusNode = FocusNode();

  /// Shows the hero **KIKITRIS** logo splash card on launch (and whenever the
  /// player taps the KIKITRIS emblem in the top HUD!).
  bool _showTitleSplash = true;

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

  void _dismissSplashAndFocus() {
    if (_showTitleSplash) {
      setState(() => _showTitleSplash = false);
    }
    _game.audio.onUserGestureUnlock();
    _rootFocusNode.requestFocus();
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (_showTitleSplash && event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.space ||
          event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.arrowLeft ||
          event.logicalKey == LogicalKeyboardKey.arrowRight ||
          event.logicalKey == LogicalKeyboardKey.arrowUp ||
          event.logicalKey == LogicalKeyboardKey.arrowDown ||
          event.logicalKey == LogicalKeyboardKey.keyW ||
          event.logicalKey == LogicalKeyboardKey.keyA ||
          event.logicalKey == LogicalKeyboardKey.keyS ||
          event.logicalKey == LogicalKeyboardKey.keyD) {
        setState(() => _showTitleSplash = false);
      }
    }
    return _game.handleFlutterKeyEvent(event);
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
        onKeyEvent: _onKeyEvent,
        child: Scaffold(
          backgroundColor: const Color(0xFF081B33),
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
                        // 1. Top Mobile HUD with KIKITRIS Emblem + Dress Stripe Ribbon
                        FastrisHudBar(
                          snapshot: snapshot,
                          onShowLogoSplash: () {
                            setState(
                                () => _showTitleSplash = !_showTitleSplash);
                            _rootFocusNode.requestFocus();
                          },
                          onToggleControlMode: () {
                            _game.toggleControlMode();
                            _rootFocusNode.requestFocus();
                          },
                          onToggleMute: () {
                            _game.toggleMute();
                            _rootFocusNode.requestFocus();
                          },
                          onRestart: () {
                            setState(() => _showTitleSplash = false);
                            _game.restartLevel();
                            _rootFocusNode.requestFocus();
                          },
                          onSelectLevel: (idx) {
                            setState(() => _showTitleSplash = false);
                            _game.loadLevel(idx);
                            _rootFocusNode.requestFocus();
                          },
                        ),

                        // 2. Flame Playfield Arena + KIKITRIS Title Splash + Win/Game Over Overlays
                        Expanded(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: _dismissSplashAndFocus,
                                onPanStart: (_) {
                                  _dismissSplashAndFocus();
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
                              if (_showTitleSplash)
                                KikitrisTitleOverlay(
                                  onPlay: _dismissSplashAndFocus,
                                ),
                            ],
                          ),
                        ),

                        // 3. Switchable Bottom Control Deck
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
                          color: const Color(0xFFFFFDF9),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: const Color(0xFF184B8C),
                            width: 3,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x73000000),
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
