import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'update_progress_stub.dart' if (dart.library.io) 'update_progress.dart';

enum UpdatePhase { downloading, done, skipped }

/// Açılışta Shorebird güncellemesi.
/// Android: güncelleme varsa beklenir, iner ve uygulama kendini yeniden başlatır.
/// iOS: Apple uygulamanın kendini kapatmasını istemez. Shorebird arka planda indirir (auto_update),
/// yenisi sonraki açılışta gelir; ekran gösterilmez, kimse beklemez.
/// Burada ne ters giderse gitsin uygulama normal açılır.
class AppUpdate extends ChangeNotifier {
  AppUpdate({
    ShorebirdUpdater? updater,
    Future<(int, int)?> Function() read = readUpdateProgress,
    Future<void> Function() restart = _restartApp,
  })  : _updater = updater,
        _read = read,
        _restart = restart;
  static final AppUpdate i = AppUpdate();

  static const checkLimit = Duration(seconds: 4);
  static const stallLimit = Duration(seconds: 15);
  static const totalLimit = Duration(minutes: 2);
  static const _key = 'update_restarted_for';

  final Future<(int, int)?> Function() _read;
  final Future<void> Function() _restart;
  ShorebirdUpdater? _updater;

  UpdatePhase phase = UpdatePhase.downloading;
  int? doneBytes, totalBytes;

  /// İndirme ekranı açılmalı mı? İnternet yoksa ya da yanıt gecikirse hayır.
  Future<bool> needed() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      final u = _updater ??= ShorebirdUpdater();
      if (!u.isAvailable) return false;
      final status = await u.checkForUpdate().timeout(checkLimit);
      if (status == UpdateStatus.outdated) return true;
      return status == UpdateStatus.restartRequired && await _waiting() != null;
    } catch (_) {
      return false;
    }
  }

  /// Yeniden başlatınca çalışacak yama; yoksa ya da onun için zaten başlatıldıysa null (sonsuz döngü olmasın).
  Future<int?> _waiting() async {
    final now = (await _updater!.readCurrentPatch())?.number ?? 0;
    final next = (await _updater!.readNextPatch())?.number ?? 0;
    if (next == now) return null;
    final p = await SharedPreferences.getInstance();
    return p.getInt(_key) == next ? null : next;
  }

  /// İndirir, bitince [phase] done olur. Takılırsa skipped: uygulama açılır, indirme arkada sürer.
  Future<void> run() async {
    var failed = false;
    unawaited(_updater!.update().catchError((Object _) => failed = true));
    final total = Stopwatch()..start(), still = Stopwatch()..start();
    while (true) {
      try {
        // update(), Shorebird'ün açılışta başlattığı indirme sürüyorsa hemen döner: bitişi yama numarasından anlarız.
        if (await _waiting() != null) return _set(UpdatePhase.done);
      } catch (_) {}
      if (failed || still.elapsed > stallLimit || total.elapsed > totalLimit) return _set(UpdatePhase.skipped);
      final p = await _read();
      if (p != null && (p.$1 != doneBytes || p.$2 != totalBytes)) {
        doneBytes = p.$1;
        totalBytes = p.$2;
        still.reset();
        notifyListeners();
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
  }

  void _set(UpdatePhase p) {
    phase = p;
    notifyListeners();
  }

  Future<void> restart() async {
    final next = await _waiting();
    if (next == null) return;
    await (await SharedPreferences.getInstance()).setInt(_key, next);
    await _restart();
  }

  static Future<void> _restartApp() => const MethodChannel('rythmo/restart').invokeMethod<void>('restart');
}
