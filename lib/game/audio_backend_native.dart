import 'dart:async';
import 'package:flutter/services.dart';

/// Native Android / iOS audio backend communicating over the lightweight
/// built-in `kikitris/audio` MethodChannel (Android `SoundPool` + `MediaPlayer`).
/// Zero JNI FFI packages, zero `cacheDir` file extraction!
class PlatformAudioBackend {
  static const MethodChannel _channel = MethodChannel('kikitris/audio');

  bool get _hasBinding {
    try {
      ServicesBinding.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  void startBgm() {
    if (!_hasBinding) return;
    unawaited(_safeInvoke('startBgm'));
  }

  void setMuted(bool muted) {
    if (!_hasBinding) return;
    unawaited(_safeInvoke('setMuted', {'muted': muted}));
  }

  void playSfx(String asset, double volume) {
    if (!_hasBinding) return;
    unawaited(_safeInvoke('playSfx', {'asset': asset, 'volume': volume}));
  }

  Future<void> _safeInvoke(String method, [Map<String, Object?>? args]) async {
    try {
      await _channel.invokeMethod<void>(method, args);
    } catch (_) {
      // Safe no-op in headless unit tests or unsupported desktop hosts
    }
  }

  void dispose() {}
}
