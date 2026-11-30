import 'audio_backend_native.dart'
    if (dart.library.js_interop) 'audio_backend_web.dart';

/// Zero-JNI cross-platform arcade audio manager for **KIKITRIS**.
class FastrisAudioService {
  FastrisAudioService({this.enabledInTests = false});

  final bool enabledInTests;
  final PlatformAudioBackend _backend = PlatformAudioBackend();

  bool _isMuted = false;
  bool _disposed = false;
  DateTime _lastStepTime = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastBumpTime = DateTime.fromMillisecondsSinceEpoch(0);

  bool get isMuted => _isMuted;

  void onUserGestureUnlock() {
    if (_disposed || _isMuted) return;
    _backend.startBgm();
  }

  void toggleMute() {
    setMuted(!_isMuted);
  }

  void setMuted(bool muted) {
    if (_isMuted == muted) return;
    _isMuted = muted;
    _backend.setMuted(_isMuted);
  }

  void playStep() {
    if (_disposed || _isMuted) return;
    final now = DateTime.now();
    if (now.difference(_lastStepTime).inMilliseconds < 95) return;
    _lastStepTime = now;
    _backend.playSfx('audio/step.wav', 0.30);
  }

  void playWallBump() {
    if (_disposed || _isMuted) return;
    final now = DateTime.now();
    if (now.difference(_lastBumpTime).inMilliseconds < 320) return;
    _lastBumpTime = now;
    _backend.playSfx('audio/wall_bump.wav', 0.50);
  }

  void playGapSnap({required int comboStreak}) {
    if (_disposed || _isMuted) return;
    final idx = comboStreak.clamp(1, 5);
    _backend.playSfx('audio/snap_$idx.wav', 0.78);
  }

  void playLineLocked() {
    if (_disposed || _isMuted) return;
    _backend.playSfx('audio/line_lock.wav', 0.85);
  }

  void playExtraLife() {
    if (_disposed || _isMuted) return;
    _backend.playSfx('audio/extra_life.wav', 0.85);
  }

  void playLifeLost() {
    if (_disposed || _isMuted) return;
    _backend.playSfx('audio/life_lost.wav', 0.80);
  }

  void playGameOver() {
    if (_disposed || _isMuted) return;
    _backend.playSfx('audio/game_over.wav', 0.82);
  }

  void playLevelWin() {
    if (_disposed || _isMuted) return;
    _backend.playSfx('audio/level_win.wav', 0.88);
  }

  void dispose() {
    _disposed = true;
    _backend.dispose();
  }
}
