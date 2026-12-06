import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'l10n.dart';
import 'rhythms.dart';
import 'state.dart';
import 'browser_reminders_stub.dart' if (dart.library.js_interop) 'browser_reminders.dart' as browser;

/// Günlük hatırlatma: her akşam 19:00'da, o gün henüz ders bitirilmediyse.
/// Her gün farklı metin olsun diye 14 gün ileriye ayrı ayrı zamanlanır ve
/// her açılışta / ders bitişinde yeniden kurulur (bugün çalışıldıysa bugünkü atlanır).
class Reminders {
  Reminders._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static Timer? _browserTimer;
  static const _hour = 19;
  static const _days = 14;
  static const _baseId = 100;

  static List<(String, String)> get _messages => [
        (t('Pulsi seni bekliyor 💓', 'Pulsi is waiting for you 💓'), t('Bugün kısa bir derse ne dersin?', 'Today’s lesson takes just a few minutes.')),
        (t('Bir ritim, birkaç dakika ⚡', 'One rhythm, a few minutes ⚡'), t('Kısa bir tur at, gözün monitöre alışsın.', 'Take a quick round and train your eye for the monitor.')),
        _rhythmReminder,
        (t('Monitör başına geç 🩺', 'Back to the monitor 🩺'), t('Yeni bir ritim öğrenmenin tam zamanı.', 'It’s the perfect time to learn a new rhythm.')),
        (t('Günlük hedefin seni bekliyor 🎯', 'Your daily goal is waiting 🎯'), t('Bugün de 50 XP hedefine ulaş.', 'Hit your 50 XP goal today too.')),
        (t('Sıralamada yerini koru 🏆', 'Hold your spot on the board 🏆'), t('Haftalık sıralamada bir ders fark yaratır.', 'One lesson can move you up the weekly board.')),
        (t('Kalbin dilini unutma 💬', 'Keep speaking the heart’s language 💬'), t('Son öğrendiğin ritmi bir kez daha dene.', 'A short review makes it stick.')),
      ];

  static (String, String) get _rhythmReminder {
    final title = t('Ventriküler fibrilasyon mu, ventriküler taşikardi mi? 🤔', 'Ventricular fibrillation or ventricular tachycardia? 🤔');
    final names = englishRhythmNames(const ['vf', 'vt'], visibleText: title);
    final message = t('Bugün iki ritmi bir alıştırmada karşılaştır.', 'Seconds matter in the field. Get a little practice in today.');
    return (title, [if (names.isNotEmpty) names, message].join('\n'));
  }

  static (String, String) get _streakMessage {
    final s = Progress.i.shownStreak;
    return (
      t('{0} günlük serin tehlikede 🔥', 'Your {0}-day streak is at risk 🔥', [s]),
      Progress.i.freezes > 0
          ? t('Seri koruman hazır. Bugün bir dersle serini sürdürebilirsin.', 'You have a streak freeze, but save it! One lesson keeps your streak alive.')
          : t('Bugün henüz çalışmadın. Tek bir ders serini kurtarır.', 'You haven’t studied today. One lesson saves your streak.'),
    );
  }

  /// Kişisel tekrar: en çok yanılınan ritmin adıyla. Yeterli veri yoksa null.
  static (String, String)? get _weakMessage {
    final weak = Progress.i.weakSpots();
    if (weak.isEmpty) return null;
    final r = rhythmById(weak.first.key);
    if (r == null) return null;
    return (
      t('{0} seni bekliyor 🎯', 'Time to revisit {0} 🎯', [r.name]),
      t('Bu ritimde birkaç kez yanıldın. Kısa bir tekrar fark yaratır.', 'You slipped on this one a few times. A quick review makes the difference.'),
    );
  }

  /// Günlük görevler bitmediyse akşam hatırlatmasına eklenen kanca.
  static (String, String) get _questMessage => (
        t('Günlük sandığın kapalı 🎁', 'Your daily chest is still locked 🎁'),
        t('3 görevi tamamla, sandığını aç.', 'Finish the 3 quests and grab the reward inside.'),
      );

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
          final message = p.shownStreak > 0 ? _streakMessage : _messages[next.day % _messages.length];
          browser.showReminder(message.$1, message.$2);
        }
        schedule();
      });
      return;
    }
    if (!_ready) return;
    try {
      for (var i = 0; i < _days; i++) {
        await _plugin.cancel(id: _baseId + i);
      }
      if (!enabled) return;
      final pr = Progress.i;
      final studiedToday = pr.lastDay == pr.today;
      final now = tz.TZDateTime.now(tz.local);
      final msgs = _messages;
      final weak = _weakMessage;
      final details = NotificationDetails(
        android: AndroidNotificationDetails('daily', t('Günlük hatırlatma', 'Daily reminder'), channelDescription: t('Günlük çalışma hatırlatması', 'Daily study reminder'), importance: Importance.defaultImportance),
        iOS: const DarwinNotificationDetails(),
      );
      for (var d = 0; d < _days; d++) {
        final at = tz.TZDateTime(tz.local, now.year, now.month, now.day + d, _hour);
        if (!at.isAfter(now)) continue;
        if (d == 0 && studiedToday) continue;
        // "Serin tehlikede" yalnızca kesin doğruysa: bugün (henüz çalışılmadı) ya da
        // bugün çalışıldıysa yarın. Bugün çalışılmazsa seri yarına zaten bozulur.
        final streakAtRisk = pr.shownStreak > 0 && ((d == 0 && !studiedToday) || (d == 1 && studiedToday));
        // Seri yoksa birkaç günde bir günlük sandık kancası.
        // Zorlandığı bir ritim varsa iki günde bir onun adıyla kişisel tekrar hatırlatması.
        final m = streakAtRisk
            ? _streakMessage
            : (weak != null && d.isOdd ? weak : ((at.day + d) % 3 == 0 ? _questMessage : msgs[(at.day + d) % msgs.length]));
        await _plugin.zonedSchedule(
          id: _baseId + d,
          scheduledDate: at,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: m.$1,
          body: m.$2,
        );
      }
    } catch (_) {}
  }
}
