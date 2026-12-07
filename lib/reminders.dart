import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'notif_text.dart';
import 'rhythms.dart';
import 'state.dart';
import 'browser_reminders_stub.dart' if (dart.library.js_interop) 'browser_reminders.dart' as browser;

/// Kullanıcıyı uygulamaya geri çeken yerel bildirimler, kullanıcının seçtiği dilde ([NotifText]).
///
/// * Her akşam 19:00: o gün henüz çalışılmadıysa. Metin günden güne değişir; zorlandığı ritim,
///   günlük sandık, hafta sonu lig hatırlatması ve günün ritmi arasında döner.
/// * Seri tehlikedeyse 19:00'da uyarı, 21:30'da "son şans".
/// * Uygulama açılmazsa 2., 5., 10., 21. ve 30. günde "geri dön" bildirimleri.
///
/// Hepsi her açılışta, öne gelişte, ders bitişinde ve dil değişince yeniden kurulur; kullanıcı
/// çalıştıkça gereksiz olanlar iptal edilir.
class Reminders {
  Reminders._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static Timer? _browserTimer;
  static const _hour = 19;
  static const _lastCallHour = 21, _lastCallMinute = 30;
  static const _days = 14;
  static const _baseId = 100;
  static const _lastCallId = 130;
  static const _backId = 140;

  /// Geri dönüş bildirimlerinin gün sayıları ve [NotifText.back] içindeki metin sırası.
  static const _backDays = {2: 0, 5: 1, 10: 2, 21: 3, 30: 1};

  static NotifText get _tx => NotifText.current;

  static (String, String) _daily(int i) {
    final d = _tx.daily;
    return d[i % d.length];
  }

  static (String, String) get _streakMessage {
    final s = Progress.i.shownStreak;
    return (fillNotif(_tx.streakTitle, [s]), Progress.i.freezes > 0 ? _tx.streakBodyFreeze : _tx.streakBody);
  }

  static (String, String) get _lastCallMessage => (fillNotif(_tx.lastCallTitle, [Progress.i.shownStreak]), _tx.lastCallBody);

  /// Kişisel tekrar: en çok yanılınan ritmin adıyla. Yeterli veri yoksa null.
  static (String, String)? get _weakMessage {
    final weak = Progress.i.weakSpots();
    if (weak.isEmpty) return null;
    final r = rhythmById(weak.first.key);
    if (r == null) return null;
    return (fillNotif(_tx.weakTitle, [r.name]), _tx.weakBody);
  }

  static (String, String) get _questMessage => (_tx.questTitle, _tx.questBody);
  static (String, String) get _leagueMessage => (_tx.leagueTitle, _tx.leagueBody);

  static bool get enabled => Progress.i.reminders;

  static Future<void> init() async {
    if (_ready || kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        // Saat dilimi bulunamazsa UTC kalır; hatırlatma birkaç saat kayabilir ama uygulama etkilenmez.
      }
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_stat_pulse'),
          iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
        ),
      );
      _ready = true;
    } catch (_) {}
  }

  /// İlk dersten sonra bir kez izin ister (açılışta rahatsız etmemek için).
  static Future<void> askOnce() async {
    if (!_ready) return;
    final p = await SharedPreferences.getInstance();
    if (p.getBool('askedNotif') ?? false) return;
    await p.setBool('askedNotif', true);
    try {
      await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert: true, badge: false, sound: true);
      await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    } catch (_) {}
    await schedule();
  }

  static Future<void> setEnabled(bool on) async {
    if (kIsWeb && on) on = await browser.requestPermission();
    await Progress.i.setFlag('reminders', on);
    if (on) {
      // Kullanıcı açıkça açtı: izin daha önce sorulduysa bile tekrar sor (iOS gerekirse sessizce geçer).
      final p = await SharedPreferences.getInstance();
      await p.setBool('askedNotif', false);
      await askOnce();
    } else {
      await schedule();
    }
  }

  static Future<void> schedule() async {
    if (kIsWeb) {
      _browserTimer?.cancel();
      if (!enabled) return;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day, _hour);
      final next = today.isAfter(now) ? today : DateTime(now.year, now.month, now.day + 1, _hour);
      _browserTimer = Timer(next.difference(now), () {
        final p = Progress.i;
        if (enabled && p.lastDay != p.today) {
          final message = p.shownStreak > 0 ? _streakMessage : _daily(next.day);
          browser.showReminder(message.$1, message.$2);
        }
        schedule();
      });
      return;
    }
    if (!_ready) return;
    try {
      for (var i = 0; i <= _days; i++) {
        await _plugin.cancel(id: _baseId + i);
      }
      for (var i = 0; i < 2; i++) {
        await _plugin.cancel(id: _lastCallId + i);
      }
      for (var i = 0; i <= 30; i++) {
        await _plugin.cancel(id: _backId + i);
      }
      if (!enabled) return;
      final pr = Progress.i;
      final studiedToday = pr.lastDay == pr.today;
      final now = tz.TZDateTime.now(tz.local);
      final weak = _weakMessage;
      final details = NotificationDetails(
        android: AndroidNotificationDetails('daily', _tx.channel, channelDescription: _tx.channelDesc, importance: Importance.high),
        iOS: const DarwinNotificationDetails(),
      );
      Future<void> at(int id, tz.TZDateTime when, (String, String) m) async {
        if (!when.isAfter(now)) return;
        await _plugin.zonedSchedule(
          id: id,
          scheduledDate: when,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: m.$1,
          body: m.$2,
        );
      }

      for (var d = 0; d <= _days; d++) {
        final when = tz.TZDateTime(tz.local, now.year, now.month, now.day + d, _hour);
        if (d == 0 && studiedToday) continue;
        // "Serin tehlikede" yalnızca kesin doğruysa: bugün (henüz çalışılmadı) ya da
        // bugün çalışıldıysa yarın. Bugün çalışılmazsa seri yarına zaten bozulur.
        final streakAtRisk = pr.shownStreak > 0 && ((d == 0 && !studiedToday) || (d == 1 && studiedToday));
        final back = _backDays[d];
        final (String, String) m;
        if (streakAtRisk) {
          m = _streakMessage;
        } else if (back != null) {
          m = _tx.back[back];
        } else if (when.weekday == DateTime.sunday) {
          m = _leagueMessage;
        } else if (weak != null && d.isOdd) {
          m = weak;
        } else if ((when.day + d) % 3 == 0) {
          m = _questMessage;
        } else {
          m = _daily(when.day + d);
        }
        await at(_baseId + d, when, m);
        // Gece son çağrı: seri gerçekten o gün bozulacaksa.
        if (streakAtRisk) {
          await at(_lastCallId + d, tz.TZDateTime(tz.local, now.year, now.month, now.day + d, _lastCallHour, _lastCallMinute), _lastCallMessage);
        }
      }
      // 14 günden sonra: uygulamaya hiç dönmeyen kullanıcı için seyrek geri dönüş bildirimleri.
      for (final e in _backDays.entries) {
        if (e.key <= _days) continue;
        await at(_backId + e.key, tz.TZDateTime(tz.local, now.year, now.month, now.day + e.key, _hour), _tx.back[e.value]);
      }
    } catch (_) {}
  }
}
