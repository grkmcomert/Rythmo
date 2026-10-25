import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'state.dart';

/// Ses efektleri + arka plan müziği + titreşim. Hata verirse sessizce yutar,
/// oyun sesten dolayı asla çökmez. Seviyeler ayarlardan değişir.
class Audio {
  Audio._();

  static const _names = ['tap', 'correct', 'wrong', 'complete', 'fail', 'beep', 'xp'];
  static final Map<String, AudioPlayer> _fx = {};
  static AudioPlayer? _bgm;
  static bool _bgmStarted = false;
  static bool _ducked = false;
  static Timer? _fade;

  /// Efektler ses odağı istemez: istese Android müziği "odak kaybı" sayıp durdurur.
  static final _fxContext = AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build();

  static Future<void> init() async {
    try {
      for (final n in _names) {
        final p = AudioPlayer();
        await p.setAudioContext(_fxContext);
        await p.setPlayerMode(PlayerMode.lowLatency);
        await p.setReleaseMode(ReleaseMode.stop);
        _fx[n] = p;
      }
      final b = AudioPlayer();
      // Müzik Android'de odağı tutar (başka uygulama müzik açınca susar); iOS oturumu efektlerle ortaktır.
      await b.setAudioContext(AudioContext(android: AudioContextConfig().buildAndroid(), iOS: _fxContext.iOS));
      await b.setReleaseMode(ReleaseMode.loop);
      await b.setVolume(0);
      _bgm = b;
    } catch (_) {}
  }

  /// Arka plan müziği kısık başlar; derste daha da kısılır ki dikkat dağıtmasın.
  static double get _musicVolume => (0.3 * Progress.i.musicVol * (_ducked ? 0.35 : 1)).clamp(0.0, 1.0).toDouble();

  /// Sesi [ms] içinde hedef seviyeye yumuşakça taşır.
  static void _fadeTo(double target, {int ms = 900}) {
    final b = _bgm;
    if (b == null) return;
    _fade?.cancel();
    const steps = 15;
    final from = b.volume;
    var i = 0;
    _fade = Timer.periodic(Duration(milliseconds: ms ~/ steps), (tm) {
      i++;
      try {
        b.setVolume(from + (target - from) * (i / steps));
      } catch (_) {}
      if (i >= steps) tm.cancel();
    });
  }

  /// Ders ekranı açılınca müziği kısar, kapanınca geri getirir.
  static void duck(bool on) {
    if (_ducked == on) return;
    _ducked = on;
    if (_bgmStarted) _fadeTo(_musicVolume, ms: 600);
  }

  static Future<void> _play(String n, double base) async {
    if (!Progress.i.sfx) return;
    final p = _fx[n];
    if (p == null) return;
    final v = (base * Progress.i.sfxVol).clamp(0.0, 1.0).toDouble();
    if (v <= 0.01) return;
    try {
      await p.stop();
      await p.play(AssetSource('audio/$n.wav'), volume: v);
    } catch (_) {}
  }

  static void _hap(void Function() f) {
    if (Progress.i.haptics) f();
  }

  static void tap() {
    _play('tap', 0.8);
    _hap(HapticFeedback.selectionClick);
  }

  static void correct() {
    _play('correct', 0.75);
    _hap(HapticFeedback.lightImpact);
  }

  static void wrong() {
    _play('wrong', 0.65);
    _hap(HapticFeedback.heavyImpact);
  }

  static void complete() {
    _play('complete', 0.8);
    _hap(HapticFeedback.mediumImpact);
  }

  static void fail() {
    _play('fail', 0.7);
    _hap(HapticFeedback.heavyImpact);
  }

  static void beep() => _play('beep', 0.5);
  static void xp() => _play('xp', 0.7);

  static Future<void> startMusic() async {
    if (!Progress.i.music || _bgmStarted) return;
    try {
      // Ses oynatıcıları arka planda hazırlanıyor; açılışta henüz hazır değilse biraz bekle.
      for (var i = 0; i < 20 && _bgm == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }
      final b = _bgm;
      if (b == null || !Progress.i.music) return;
      await b.setVolume(0);
      await b.play(AssetSource('audio/music.wav'), volume: 0);
      _bgmStarted = true;
      _fadeTo(_musicVolume, ms: 2500);
    } catch (_) {}
  }

  static Future<void> applyMusicVolume() async {
    _fade?.cancel();
    try {
      await _bgm?.setVolume(_musicVolume);
    } catch (_) {}
  }

  static Future<void> stopMusic() async {
    _fade?.cancel();
    try {
      await _bgm?.stop();
      _bgmStarted = false;
    } catch (_) {}
  }

  static Future<void> pauseMusic() async {
    try {
      await _bgm?.pause();
    } catch (_) {}
  }

  static Future<void> resumeMusic() async {
    if (!Progress.i.music || !_bgmStarted) return;
    try {
      await _bgm?.resume();
    } catch (_) {}
  }

  static Future<void> setMusic(bool on) async {
    await Progress.i.setFlag('music', on);
    if (on) {
      await startMusic();
    } else {
      await stopMusic();
    }
  }
}
