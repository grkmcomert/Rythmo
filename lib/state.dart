import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tüm ilerleme tek yerde: kullanıcı adı, XP, haftalık XP, gün serisi, ders yıldızları,
/// ritim istatistikleri, Pro durumu ve ayarlar.
class Progress extends ChangeNotifier {
  Progress._();
  static final Progress i = Progress._();

  static const dailyGoal = 50;

  SharedPreferences? _p;
  String name = '';
  int xp = 0;
  int streak = 0;
  int bestStreak = 0;
  String lastDay = '';
  int dayXp = 0;
  String dayXpDate = '';
  String weekId = '';
  int weekXp = 0;
  bool welcomed = false;
  /// Etkin Pro durumu: mağaza aboneliği ya da gizli PIN ile açılan Pro.
  bool pro = false;

  /// RevenueCat'ten gelen abonelik durumu.
  bool storePro = false;

  /// Profil sekmesine uzun basıp PIN ile açılan Pro (mağazadan bağımsız, aynı PIN'le kapanır).
  bool pinPro = false;
  bool sfx = true;
  bool music = true;
  bool haptics = true;
  bool reminders = true;
  double sfxVol = 0.6;
  double musicVol = 0.5;
  int lessonsSinceAd = 0;
  final Map<String, int> stars = {};

  /// ritim id -> [doğru, yanlış]
  final Map<String, List<int>> stats = {};

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _p = p;
    name = p.getString('name') ?? '';
    xp = p.getInt('xp') ?? 0;
    streak = p.getInt('streak') ?? 0;
    bestStreak = p.getInt('bestStreak') ?? streak;
    lastDay = p.getString('lastDay') ?? '';
    dayXp = p.getInt('dayXp') ?? 0;
    dayXpDate = p.getString('dayXpDate') ?? '';
    weekId = p.getString('weekId') ?? '';
    weekXp = p.getInt('weekXp') ?? 0;
    welcomed = p.getBool('welcomed') ?? false;
    storePro = p.getBool('pro') ?? false;
    pinPro = p.getBool('pinPro') ?? false;
    pro = storePro || pinPro;
    sfx = p.getBool('sfx') ?? true;
    music = p.getBool('music') ?? true;
    haptics = p.getBool('haptics') ?? true;
    reminders = p.getBool('reminders') ?? true;
    sfxVol = p.getDouble('sfxVol') ?? 0.6;
    musicVol = p.getDouble('musicVol') ?? 0.5;
    stars.clear();
    for (final s in p.getStringList('done') ?? const <String>[]) {
      final k = s.lastIndexOf(':');
      if (k > 0) stars[s.substring(0, k)] = int.tryParse(s.substring(k + 1)) ?? 1;
    }
    stats.clear();
    for (final s in p.getStringList('rstats') ?? const <String>[]) {
      final parts = s.split(':');
      if (parts.length == 3) stats[parts[0]] = [int.tryParse(parts[1]) ?? 0, int.tryParse(parts[2]) ?? 0];
    }
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// ISO-8601 hafta kimliği, örn. 2026-W43. Haftalık sıralama bununla gruplanır.
  static String weekOf(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    final thursday = day.add(Duration(days: 4 - day.weekday));
    final week = (thursday.difference(DateTime(thursday.year, 1, 1)).inDays ~/ 7) + 1;
    return '${thursday.year}-W${week.toString().padLeft(2, '0')}';
  }

  String get today => _fmt(DateTime.now());
  String get currentWeek => weekOf(DateTime.now());
  int get shownWeekXp => weekId == currentWeek ? weekXp : 0;

  /// Ekranda gösterilecek seri: dün de çalıştıysan sürer, yoksa sıfırlanır.
  int get shownStreak {
    if (lastDay.isEmpty) return 0;
    final last = DateTime.tryParse(lastDay);
    if (last == null) return 0;
    final n = DateTime.now();
    final diff = DateTime(n.year, n.month, n.day).difference(DateTime(last.year, last.month, last.day)).inDays;
    return diff <= 1 ? streak : 0;
  }

  int get todayXp => dayXpDate == today ? dayXp : 0;
  bool isDone(String id) => stars.containsKey(id);
  int starsOf(String id) => stars[id] ?? 0;
  int get doneCount => stars.length;
  int get perfectCount => stars.values.where((s) => s >= 3).length;
  int get level => xp ~/ 120 + 1;
  int get levelXp => xp % 120;

  /// Cevap sonucunu ritim bazında kaydeder (Pro: zayıf nokta analizi için).
  void recordAnswer(String? rhythmId, bool ok) {
    if (rhythmId == null) return;
    final s = stats.putIfAbsent(rhythmId, () => [0, 0]);
    s[ok ? 0 : 1]++;
  }

  /// En az [minTries] denemesi olan ritimler, hata oranına göre en kötüden iyiye.
  List<MapEntry<String, double>> weakSpots({int minTries = 3}) {
    final out = <MapEntry<String, double>>[];
    stats.forEach((id, v) {
      final total = v[0] + v[1];
      if (total >= minTries && v[1] > 0) out.add(MapEntry(id, v[1] / total));
    });
    out.sort((a, b) => b.value.compareTo(a.value));
    return out;
  }

  void _addXp(int gained) {
    xp += gained;
    if (dayXpDate != today) {
      dayXpDate = today;
      dayXp = 0;
    }
    dayXp += gained;
    if (weekId != currentWeek) {
      weekId = currentWeek;
      weekXp = 0;
    }
    weekXp += gained;
  }

  Future<void> finishLesson(String id, int starCount, int gained, {bool record = true}) async {
    _addXp(gained);
    if (lastDay != today) {
      streak = shownStreak > 0 ? streak + 1 : 1;
      lastDay = today;
    }
    if (streak > bestStreak) bestStreak = streak;
    if (record) {
      final old = stars[id] ?? 0;
      if (starCount > old) stars[id] = starCount;
    }
    lessonsSinceAd++;
    await _save();
    notifyListeners();
  }

  /// Ödüllü reklamdan gelen ek XP.
  Future<void> bonusXp(int gained) async {
    _addXp(gained);
    await _save();
    notifyListeners();
  }

  Future<void> setName(String n) async {
    name = n.trim();
    await _p?.setString('name', name);
    notifyListeners();
  }

  /// Mağaza abonelik durumu (RevenueCat). PIN ile açılan Pro'yu etkilemez.
  Future<void> setPro(bool v) async {
    if (storePro == v) return;
    storePro = v;
    pro = storePro || pinPro;
    await _p?.setBool('pro', v);
    notifyListeners();
  }

  /// Gizli PIN: Pro'yu açar ya da kapatır. Yeni durumu döner.
  Future<bool> togglePinPro() async {
    pinPro = !pinPro;
    pro = storePro || pinPro;
    await _p?.setBool('pinPro', pinPro);
    notifyListeners();
    return pinPro;
  }

  Future<void> setFlag(String key, bool v) async {
    switch (key) {
      case 'sfx':
        sfx = v;
        break;
      case 'music':
        music = v;
        break;
      case 'haptics':
        haptics = v;
        break;
      case 'reminders':
        reminders = v;
        break;
      case 'welcomed':
        welcomed = v;
        break;
    }
    await _p?.setBool(key, v);
    notifyListeners();
  }

  Future<void> setVolume(String key, double v) async {
    if (key == 'sfxVol') sfxVol = v;
    if (key == 'musicVol') musicVol = v;
    await _p?.setDouble(key, v);
    notifyListeners();
  }

  /// İlerlemeyi siler. Pro üyelik, ad ve ayarlar silinmez.
  Future<void> reset() async {
    xp = 0;
    streak = 0;
    bestStreak = 0;
    lastDay = '';
    dayXp = 0;
    dayXpDate = '';
    weekId = '';
    weekXp = 0;
    stars.clear();
    stats.clear();
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final p = _p;
    if (p == null) return;
    await p.setInt('xp', xp);
    await p.setInt('streak', streak);
    await p.setInt('bestStreak', bestStreak);
    await p.setString('lastDay', lastDay);
    await p.setInt('dayXp', dayXp);
    await p.setString('dayXpDate', dayXpDate);
    await p.setString('weekId', weekId);
    await p.setInt('weekXp', weekXp);
    await p.setStringList('done', stars.entries.map((e) => '${e.key}:${e.value}').toList());
    await p.setStringList('rstats', stats.entries.map((e) => '${e.key}:${e.value[0]}:${e.value[1]}').toList());
  }
}
