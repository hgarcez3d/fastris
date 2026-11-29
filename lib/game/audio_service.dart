import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Crash-hardened cross-platform (Android, iOS, Web) arcade audio service for **KIKITRIS**.
///
/// Android-specific stability protections:
/// 1. Configures game `AudioContext` with `AndroidAudioFocus.none` so pooled SFX
///    players never fight `_bgmPlayer` or flood Android's `AudioManager` binder.
/// 2. Pre-warms `AudioCache.instance.loadAll(...)` sequentially ONCE before any
///    `AudioPlayer` plays, preventing concurrent `cacheDir` file-extraction
///    truncation/corruption races on Android!
/// 3. Uses strict per-voice `_voiceBusy` locks so two async `MediaPlayer`
///    commands never collide on the same native player instance.
class FastrisAudioService {
  FastrisAudioService({this.enabledInTests = false});

  final bool enabledInTests;

  static const List<String> _allAudioAssets = [
    'audio/step.wav',
    'audio/wall_bump.wav',
    'audio/snap_1.wav',
    'audio/snap_2.wav',
    'audio/snap_3.wav',
    'audio/snap_4.wav',
    'audio/snap_5.wav',
    'audio/line_lock.wav',
    'audio/extra_life.wav',
    'audio/life_lost.wav',
    'audio/game_over.wav',
    'audio/level_win.wav',
    'audio/bgm_loop.wav',
  ];

  bool _isMuted = false;
  bool _disposed = false;
  bool _initStarted = false;
  bool _cacheReady = false;
  bool _bgmDesired = false;
  bool _bgmPlaying = false;

  AudioPlayer? _bgmPlayer;
  final List<AudioPlayer> _sfxPool = [];
  final List<bool> _voiceBusy = [];
  int _poolCursor = 0;
  DateTime _lastStepTime = DateTime.fromMillisecondsSinceEpoch(0);

  static const int _sfxPoolSize = 4;

  bool get isMuted => _isMuted;

  bool get _hasServicesBinding {
    try {
      ServicesBinding.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Pre-extracts all audio assets into `cacheDir` sequentially and sets up
  /// non-competing game AudioFocus on Android.
  Future<void> _ensureInitialized() async {
    if (_disposed || !_hasServicesBinding) return;
    if (_initStarted) return;
    _initStarted = true;

    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.ambient,
          ),
        ),
      );

      // Extract assets sequentially ONCE so multiple players never race on cacheDir!
      for (final asset in _allAudioAssets) {
        if (_disposed) return;
        await AudioCache.instance.load(asset);
      }

      for (int i = 0; i < _sfxPoolSize; i++) {
        if (_disposed) return;
        final p = AudioPlayer();
        await p.setReleaseMode(ReleaseMode.stop);
        _sfxPool.add(p);
        _voiceBusy.add(false);
      }

      _cacheReady = true;

      if (_bgmDesired && !_isMuted && !_bgmPlaying && !_disposed) {
        await _startBgmInternal();
      }
    } catch (_) {
      // Gracefully degrade if audio hardware/channels are unavailable
    }
  }

  /// Unlocks audio on first user tap/drag/keypress and starts BGM once cache is ready.
  void onUserGestureUnlock() {
    if (_disposed) return;
    _bgmDesired = true;
    if (!_initStarted) {
      unawaited(_ensureInitialized());
    } else if (_cacheReady && !_isMuted && !_bgmPlaying) {
      unawaited(_startBgmInternal());
    }
  }

  void toggleMute() {
    setMuted(!_isMuted);
  }

  void setMuted(bool muted) {
    if (_isMuted == muted) return;
    _isMuted = muted;

    if (_isMuted) {
      _bgmPlaying = false;
      try {
        unawaited(_bgmPlayer?.pause());
      } catch (_) {}
    } else {
      _bgmDesired = true;
      if (_cacheReady) {
        unawaited(_startBgmInternal());
      } else {
        unawaited(_ensureInitialized());
      }
    }
  }

  Future<void> _startBgmInternal() async {
    if (_disposed || _isMuted || !_cacheReady || _bgmPlaying) return;
    _bgmPlaying = true;
    try {
      final player = _bgmPlayer ??= AudioPlayer();
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(0.28);
      await player.play(AssetSource('audio/bgm_loop.wav'));
    } catch (_) {
      _bgmPlaying = false;
    }
  }

  void playStep() {
    final now = DateTime.now();
    if (now.difference(_lastStepTime).inMilliseconds < 85) return;
    _lastStepTime = now;
    _playSfx('audio/step.wav', volume: 0.30, droppable: true);
  }

  void playWallBump() {
    _playSfx('audio/wall_bump.wav', volume: 0.52, droppable: true);
  }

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

  void _playSfx(
    String assetPath, {
    double volume = 0.75,
    bool droppable = false,
  }) {
    if (_disposed || _isMuted || !_hasServicesBinding) return;

    if (!_cacheReady) {
      unawaited(_ensureInitialized());
      return;
    }
    if (_sfxPool.isEmpty) return;

    // Pick an idle voice so we NEVER send concurrent JNI commands to one MediaPlayer!
    int chosenIdx = -1;
    for (int attempt = 0; attempt < _sfxPool.length; attempt++) {
      final idx = (_poolCursor + attempt) % _sfxPool.length;
      if (!_voiceBusy[idx]) {
        chosenIdx = idx;
        _poolCursor = (idx + 1) % _sfxPool.length;
        break;
      }
    }

    if (chosenIdx == -1) {
      // All 4 SFX channels are mid-command; drop minor step ticks safely
      if (droppable) return;
      return;
    }

    _voiceBusy[chosenIdx] = true;
    unawaited(_fireSerializedVoice(chosenIdx, assetPath, volume));
  }

  Future<void> _fireSerializedVoice(
    int voiceIdx,
    String assetPath,
    double volume,
  ) async {
    try {
      if (_disposed || voiceIdx >= _sfxPool.length) return;
      final player = _sfxPool[voiceIdx];
      await player.stop();
      if (_disposed) return;
      await player.setVolume(volume);
      if (_disposed) return;
      await player.play(AssetSource(assetPath));
    } catch (_) {
      // Swallow transient platform errors cleanly
    } finally {
      if (voiceIdx < _voiceBusy.length) {
        _voiceBusy[voiceIdx] = false;
      }
    }
  }

  void dispose() {
    _disposed = true;
    _bgmPlaying = false;
    try {
      final bgm = _bgmPlayer;
      _bgmPlayer = null;
      if (bgm != null) unawaited(bgm.dispose());
      for (final p in _sfxPool) {
        unawaited(p.dispose());
      }
    } catch (_) {}
    _sfxPool.clear();
    _voiceBusy.clear();
  }
}
