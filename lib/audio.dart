import 'dart:async';
import 'dart:math';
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

  /// Parça bitince araya giren sessizlik; uygulama arka plandayken süre dolarsa dönüşte çalar.
  static Timer? _gap;
  static bool _paused = false;
  static bool _replayPending = false;
  static const _track = 'audio/music.mp3';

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
      // Döngü yok: ~3 dk'lık parça bitince 1-2 dk sessizlik, sonra yumuşakça yeniden başlar.
      // Kısa parçanın aralıksız tekrarı bir süre sonra rahatsız ediyordu.
      await b.setReleaseMode(ReleaseMode.stop);
      b.onPlayerComplete.listen((_) => _scheduleNext());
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

  /// Oynatıcı başına son ayarlanan hız; gereksiz setPlaybackRate çağrısı yapılmasın.
  static final Map<String, double> _rate = {};

  static Future<void> _play(String n, double base, {double rate = 1.0}) async {
    if (!Progress.i.sfx) return;
    final p = _fx[n];
    if (p == null) return;
    final v = (base * Progress.i.sfxVol).clamp(0.0, 1.0).toDouble();
    if (v <= 0.01) return;
    try {
      await p.stop();
      if ((_rate[n] ?? 1.0) != rate) {
        try {
          await p.setPlaybackRate(rate);
          _rate[n] = rate;
        } catch (_) {}
      }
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

  /// Kombo: her doğru cevapta ton biraz yükselir; çarpan eşiklerinde (3, 5, 8) titreşim sertleşir.
  static void combo(int c) {
    if (c < 2) {
      correct();
      return;
    }
    _play('correct', 0.8, rate: (1.0 + (c - 1) * 0.06).clamp(1.0, 1.6).toDouble());
    final milestone = c == 3 || c == 5 || c == 8;
    _hap(milestone ? HapticFeedback.heavyImpact : HapticFeedback.mediumImpact);
  }

  /// Sandık açılışı / büyük ödül.
  static void chest({bool jackpot = false}) {
    _play('complete', 0.85, rate: jackpot ? 1.2 : 1.0);
    _hap(HapticFeedback.heavyImpact);
    Future<void>.delayed(const Duration(milliseconds: 420), () => _play('xp', 0.8, rate: jackpot ? 1.25 : 1.1));
  }

  /// Seviye atlama, seri kutlaması, lig terfisi.
  static void celebrate() {
    _play('complete', 0.9, rate: 1.1);
    _hap(HapticFeedback.heavyImpact);
    Future<void>.delayed(const Duration(milliseconds: 300), () => _hap(HapticFeedback.mediumImpact));
  }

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
      await b.play(AssetSource(_track), volume: 0);
      _bgmStarted = true;
      _fadeTo(_musicVolume, ms: 2500);
    } catch (_) {}
  }

  static void _scheduleNext() {
    _gap?.cancel();
    if (!_bgmStarted) return;
    _gap = Timer(Duration(seconds: 60 + Random().nextInt(61)), _replay);
  }

  static Future<void> _replay() async {
    final b = _bgm;
    if (b == null || !_bgmStarted || !Progress.i.music) return;
    if (_paused) {
      _replayPending = true;
      return;
    }
    try {
      await b.setVolume(0);
      await b.play(AssetSource(_track), volume: 0);
      _fadeTo(_musicVolume, ms: 4000);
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
    _gap?.cancel();
    _replayPending = false;
    try {
      await _bgm?.stop();
      _bgmStarted = false;
    } catch (_) {}
  }

  static Future<void> pauseMusic() async {
    _paused = true;
    try {
      // Sessizlik arasındaysa çalan bir şey yok; durdurulacak bir şey de yok.
      if (_bgm?.state != PlayerState.playing) return;
      await _bgm?.pause();
    } catch (_) {}
  }

  static Future<void> resumeMusic() async {
    _paused = false;
    if (!Progress.i.music || !_bgmStarted) return;
    if (_replayPending) {
      _replayPending = false;
      await _replay();
      return;
    }
    try {
      // Yalnızca gerçekten duraklatılmışsa devam et; bitmiş parçayı erken başlatma.
      if (_bgm?.state == PlayerState.paused) await _bgm?.resume();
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
