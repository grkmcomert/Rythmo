import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kullanım ölçümü (Firebase Analytics): kullanıcı hangi adımda bırakıyor?
///
/// Ölçüm yerel ayarlarda kapalı başlar (AndroidManifest, Info.plist) ve yalnızca burada açılır:
/// Avrupa'da kullanıcı izin verirse, diğer ülkelerde Profil'den kapatmadıysa. Ad, cevap ya da kullanıcı
/// kimliği gönderilmez; reklam kimliği bu ölçüme katılmaz.
class Usage extends ChangeNotifier {
  Usage({this.sink = const UsageSink(), String? country})
      : _country = country ?? PlatformDispatcher.instance.locale.countryCode;
  static final Usage i = Usage();

  final UsageSink sink;
  final String? _country;

  static const _choiceKey = 'usage_choice', _regionKey = 'usage_ask_region';

  /// Ölçümden önce izin istenen ülkeler: AB, AEA, Birleşik Krallık ve İsviçre.
  static const _askCountries = {
    'at', 'be', 'bg', 'hr', 'cy', 'cz', 'dk', 'ee', 'fi', 'fr', 'de', 'gr', 'hu', 'ie', 'it', 'lv', 'lt', 'lu', //
    'mt', 'nl', 'pl', 'pt', 'ro', 'sk', 'si', 'es', 'se', 'is', 'li', 'no', 'gb', 'ch',
  };

  /// Kullanıcının seçimi; null: henüz seçmedi.
  bool? _choice;

  /// İzin gereken bölge mi; null: henüz bilinmiyor (o sürede hiçbir şey gönderilmez).
  bool? _askRegion;
  bool _loaded = false, _live = false;

  /// Karar belli olana kadar olaylar yalnızca bellekte bekler; izin çıkmazsa silinir.
  final _waiting = <(String, Map<String, Object>)>[];

  bool get on => _choice ?? (_askRegion == false);
  bool get shouldAsk => _loaded && !kIsWeb && _choice == null && _askRegion == true;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _choice = p.getBool(_choiceKey);
    _askRegion = _askCountries.contains(_country?.toLowerCase()) ? true : p.getBool(_regionKey);
    _loaded = true;
    await _update();
  }

  /// Google'ın onay servisi bölgeyi bildirdi (bkz. Ads.init).
  Future<void> setRegion({required bool mustAsk}) async {
    final ask = mustAsk || _askCountries.contains(_country?.toLowerCase());
    if (_askRegion == ask) return;
    _askRegion = ask;
    await (await SharedPreferences.getInstance()).setBool(_regionKey, ask);
    await _update();
  }

  Future<void> choose(bool allow) async {
    _choice = allow;
    await (await SharedPreferences.getInstance()).setBool(_choiceKey, allow);
    await _update();
  }

  Future<void> _update() async {
    notifyListeners();
    if (kIsWeb || !_loaded) return;
    if (on) {
      if (_live || !await sink.setEnabled(true)) return;
      _live = true;
      final queued = List.of(_waiting);
      _waiting.clear();
      for (final (name, data) in queued) {
        await sink.log(name, data);
      }
    } else {
      if (_choice == false) _waiting.clear();
      _live = false;
      // Firebase açma ayarını cihazda saklar: önceki açılıştan açık kalmış olabilir, her seferinde kapatılır.
      await sink.setEnabled(false);
    }
  }

  /// Firebase başladı: açılışta ağ ya da Firebase hazır değilken kaçan açma isteği tekrarlanır.
  Future<void> firebaseReady() => _update();

  void log(String name, [Map<String, Object> data = const {}]) {
    if (kIsWeb) return;
    if (_live) {
      unawaited(sink.log(name, data));
    } else if (_choice != false && _waiting.length < 100) {
      _waiting.add((name, data));
    }
  }

  /// "İlerlemeyi sil": cihazdaki ölçüm kimliği de yenilenir.
  Future<void> reset() async {
    _waiting.clear();
    if (_live) await sink.reset();
  }
}

/// Firebase'e giden tek kapı; hata uygulamayı etkilemez.
class UsageSink {
  const UsageSink();

  Future<bool> setEnabled(bool v) async {
    try {
      final a = FirebaseAnalytics.instance;
      await a.setConsent(
        analyticsStorageConsentGranted: v,
        adStorageConsentGranted: false,
        adUserDataConsentGranted: false,
        adPersonalizationSignalsConsentGranted: false,
      );
      await a.setAnalyticsCollectionEnabled(v);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> log(String name, Map<String, Object> data) async {
    try {
      await FirebaseAnalytics.instance.logEvent(name: name, parameters: data.isEmpty ? null : data);
    } catch (_) {}
  }

  Future<void> reset() async {
    try {
      await FirebaseAnalytics.instance.resetAnalyticsData();
    } catch (_) {}
  }
}
