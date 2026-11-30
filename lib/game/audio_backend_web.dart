import 'package:web/web.dart' as web;

/// Lightweight HTML5 Web audio backend (`package:web` `HTMLAudioElement`).
class PlatformAudioBackend {
  web.HTMLAudioElement? _bgm;
  final List<web.HTMLAudioElement> _pool = [];
  int _cursor = 0;
  bool _muted = false;
  bool _bgmStarted = false;

  static const int _poolSize = 5;

  void startBgm() {
    if (_muted || _bgmStarted) return;
    _bgmStarted = true;
    try {
      final el = _bgm ??= web.HTMLAudioElement()
        ..src = 'assets/assets/audio/bgm_loop.wav'
        ..loop = true
        ..volume = 0.28;
      el.play();
    } catch (_) {}
  }

  void setMuted(bool muted) {
    _muted = muted;
    try {
      if (_muted) {
        _bgm?.pause();
      } else {
        _bgmStarted = false;
        startBgm();
      }
    } catch (_) {}
  }

  void playSfx(String asset, double volume) {
    if (_muted) return;
    startBgm();
    try {
      if (_pool.length < _poolSize) {
        _pool.add(web.HTMLAudioElement());
      }
      final el = _pool[_cursor % _pool.length];
      _cursor = (_cursor + 1) % _poolSize;
      el.pause();
      el.src = 'assets/assets/$asset';
      el.volume = volume.clamp(0.0, 1.0);
      el.currentTime = 0;
      el.play();
    } catch (_) {}
  }

  void dispose() {
    try {
      _bgm?.pause();
      for (final p in _pool) {
        p.pause();
      }
    } catch (_) {}
    _pool.clear();
  }
}
