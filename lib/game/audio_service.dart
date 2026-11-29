import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Cross-platform (Web, iOS, Android) arcade audio manager for **Fastris**.
///
/// Features:
/// - Round-robin SFX player pool so rapid combo snaps & line-locks never clip
/// - Ascending 5-step pentatonic scale chimes (`snap_1.wav` .. `snap_5.wav`)
/// - Seamless looping 120-BPM electronic arcade groove (`bgm_loop.wav`)
/// - Browser gesture-unlock handling & 1-tap mute toggle in the top HUD
class FastrisAudioService {
  FastrisAudioService({this.enabledInTests = false});

  final bool enabledInTests;

  bool _isMuted = false;
  bool _bgmStarted = false;
  bool _disposed = false;

  AudioPlayer? _bgmPlayer;
  final List<AudioPlayer> _sfxPool = [];
  int _poolCursor = 0;
  DateTime _lastStepTime = DateTime.fromMillisecondsSinceEpoch(0);

  static const int _sfxPoolSize = 5;

  bool get isMuted => _isMuted;

  bool get _hasServicesBinding {
    try {
      ServicesBinding.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Unlocks WebAudio on first user tap/drag/keypress and starts BGM loop.
  void onUserGestureUnlock() {
    if (_disposed || _isMuted || _bgmStarted) return;
    _startBgmLoop();
  }

  void toggleMute() {
    setMuted(!_isMuted);
  }

  void setMuted(bool muted) {
    if (_isMuted == muted) return;
    _isMuted = muted;

    if (_isMuted) {
      try {
        unawaited(_bgmPlayer?.pause());
      } catch (_) {}
    } else {
      if (_bgmStarted) {
        try {
          unawaited(_bgmPlayer?.resume());
        } catch (_) {}
      } else {
        _startBgmLoop();
      }
    }
  }

  void _startBgmLoop() {
    if (_disposed || _isMuted || !_hasServicesBinding) return;
    _bgmStarted = true;
    try {
      final player = _bgmPlayer ??= AudioPlayer();
      unawaited(_configureAndPlayBgm(player));
    } catch (_) {
      // Gracefully ignore when running inside headless unit/widget tests
    }
  }

  Future<void> _configureAndPlayBgm(AudioPlayer player) async {
    try {
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(0.30);
      await player.play(AssetSource('audio/bgm_loop.wav'));
    } catch (_) {}
  }

  void playStep() {
    final now = DateTime.now();
    if (now.difference(_lastStepTime).inMilliseconds < 65) return;
    _lastStepTime = now;
    _playSfx('audio/step.wav', volume: 0.35);
  }

  void playWallBump() {
    _playSfx('audio/wall_bump.wav', volume: 0.55);
  }

  /// Plays ascending pentatonic chime (`snap_1` .. `snap_5`) matching combo streak!
  void playGapSnap({required int comboStreak}) {
    final idx = comboStreak.clamp(1, 5);
    _playSfx('audio/snap_$idx.wav', volume: 0.78);
  }

  void playLineLocked() {
    _playSfx('audio/line_lock.wav', volume: 0.85);
  }

  void playExtraLife() {
    _playSfx('audio/extra_life.wav', volume: 0.85);
  }

  void playLifeLost() {
    _playSfx('audio/life_lost.wav', volume: 0.80);
  }

  void playGameOver() {
    _playSfx('audio/game_over.wav', volume: 0.82);
  }

  void playLevelWin() {
    _playSfx('audio/level_win.wav', volume: 0.88);
  }

  void _playSfx(String assetPath, {double volume = 0.75}) {
    if (_disposed || _isMuted || !_hasServicesBinding) return;
    onUserGestureUnlock();

    try {
      if (_sfxPool.length < _sfxPoolSize) {
        _sfxPool.add(AudioPlayer());
      }
      final player = _sfxPool[_poolCursor % _sfxPool.length];
      _poolCursor = (_poolCursor + 1) % _sfxPoolSize;
      unawaited(_fireOneShot(player, assetPath, volume));
    } catch (_) {
      // Safe no-op in headless `flutter test` environment
    }
  }

  Future<void> _fireOneShot(
    AudioPlayer player,
    String assetPath,
    double volume,
  ) async {
    try {
      await player.stop();
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(volume);
      await player.play(AssetSource(assetPath));
    } catch (_) {}
  }

  void dispose() {
    _disposed = true;
    try {
      unawaited(_bgmPlayer?.dispose());
      for (final p in _sfxPool) {
        unawaited(p.dispose());
      }
    } catch (_) {}
    _sfxPool.clear();
  }
}
