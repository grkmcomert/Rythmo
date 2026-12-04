import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'course.dart';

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
  bool pro = kIsWeb;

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

  // ── Oyun döngüsü: seri koruma, altın kalp, kombo, 60 sn rekoru, lig, günlük görevler ──
  static const maxFreezes = 2;
  static const maxGoldHearts = 3;

  /// Seri koruma (buz): çalışılmayan bir günü otomatik kapatır.
  int freezes = 0;

  /// Altın kalp: kalpler bitecekken devreye girip dersi kurtarır.
  int goldHearts = 0;
  int bestCombo = 0;
  int blitzBest = 0;

  /// Açılmış sandık sayısı (ilk ders sonrası sandık garantili).
  int chestsOpened = 0;

  /// 0 Bronz, 1 Gümüş, 2 Altın, 3 Elmas.
  int league = 0;

  /// Hafta kapanışındaki lig değişimi (+1 terfi, -1 düşme). Kullanıcıya bir kez gösterilip sıfırlanır.
  int leagueChange = 0;
  int lastWeekXp = 0;

  /// Bu açılışta otomatik harcanan seri koruma sayısı (bildirim için, kaydedilmez).
  int freezeUsed = 0;
  String questDate = '';
  final Map<String, int> quest = {};
  bool questClaimed = false;

  /// Lig eşikleri: haftayı [promoteXp] ve üstüyle bitiren terfi eder, [demoteXp] altında kalan düşer.
  static const promoteXp = [150, 300, 500, 1 << 30];
  static const demoteXp = [0, 40, 80, 120];

  /// ritim id -> [doğru, yanlış]
  final Map<String, List<int>> stats = {};

  /// Şekil varyantları kullanıcıya gösterilmiş ritimler (ders sayfası ya da atlas). Varyantlı şeritler
  /// yalnızca bunlar için sorulur; böylece öğretilmemiş bir görünüm soru olarak karşına çıkmaz.
  final Set<String> variantsSeen = {};

  /// İçerik sürümü: sürüm değişince eski kullanıcının kazanımları bir kez korunur (bkz. [load]).
  static const contentVersion = 2;
  int contentV = 0;

  /// "Tam Atlas" rozeti bir kez kazanıldıysa, sonradan yeni ritim eklense de kalır.
  bool atlasEver = false;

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
    pro = kIsWeb || storePro || pinPro;
    sfx = p.getBool('sfx') ?? true;
    music = p.getBool('music') ?? true;
    haptics = p.getBool('haptics') ?? true;
    reminders = p.getBool('reminders') ?? !kIsWeb;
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
    variantsSeen
      ..clear()
      ..addAll(p.getStringList('vseen') ?? const <String>[]);
    atlasEver = p.getBool('atlasEver') ?? false;
    contentV = p.getInt('contentV') ?? 0;
    freezes = p.getInt('freezes') ?? 0;
    goldHearts = p.getInt('goldHearts') ?? 0;
    bestCombo = p.getInt('bestCombo') ?? 0;
    blitzBest = p.getInt('blitzBest') ?? 0;
    chestsOpened = p.getInt('chestsOpened') ?? 0;
    league = p.getInt('league') ?? 0;
    leagueChange = p.getInt('leagueChange') ?? 0;
    lastWeekXp = p.getInt('lastWeekXp') ?? 0;
    questDate = p.getString('questDate') ?? '';
    questClaimed = p.getBool('questClaimed') ?? false;
    quest.clear();
    for (final s in p.getStringList('quest') ?? const <String>[]) {
      final k = s.lastIndexOf(':');
      if (k > 0) quest[s.substring(0, k)] = int.tryParse(s.substring(k + 1)) ?? 0;
    }
    freezeUsed = 0;
    final before = '$lastDay|$weekId|$league';
    _applyFreezes();
    _rollWeek();
    // Göç (bir kez): önceki sürümde bütün ritim derslerini bitirmiş kullanıcı "Tam Atlas" rozetini kaybetmesin.
    var migrated = false;
    if (contentV < contentVersion) {
      if (legacyAtlasDone()) atlasEver = true;
      contentV = contentVersion;
      migrated = true;
    }
    if (migrated || before != '$lastDay|$weekId|$league') await _save();
  }

  /// [id] ritminin şekil varyantları gösterildi: artık varyantlı şeritlerle sorulabilir.
  void markVariantsSeen(String id) {
    if (!variantsSeen.add(id)) return;
    _p?.setStringList('vseen', variantsSeen.toList());
  }

  /// Dünden önce çalışılmayan günler varsa ve yeterli seri koruma varsa seriyi kurtarır.
  void _applyFreezes() {
    if (lastDay.isEmpty || streak <= 0) return;
    final last = DateTime.tryParse(lastDay);
    if (last == null) return;
    final n = DateTime.now();
    final today0 = DateTime(n.year, n.month, n.day);
    final missed = today0.difference(DateTime(last.year, last.month, last.day)).inDays - 1;
    if (missed <= 0 || missed > freezes) return;
    freezes -= missed;
    freezeUsed += missed;
    lastDay = _fmt(today0.subtract(const Duration(days: 1)));
  }

  /// Hafta değiştiyse ligi kapatır: eşiği geçen terfi eder, altında kalan ya da hiç gelmeyen düşer.
  void _rollWeek() {
    final cw = currentWeek;
    if (weekId.isEmpty || weekId == cw) return;
    final prev = weekOf(DateTime.now().subtract(const Duration(days: 7)));
    final xpLast = weekId == prev ? weekXp : 0;
    lastWeekXp = xpLast;
    var ch = 0;
    if (xpLast >= promoteXp[league] && league < promoteXp.length - 1) {
      ch = 1;
    } else if (league > 0 && xpLast < demoteXp[league]) {
      ch = -1;
    }
    league += ch;
    if (ch != 0) leagueChange = ch;
    weekId = cw;
    weekXp = 0;
  }

  Future<void> ackLeague() async {
    leagueChange = 0;
    await _p?.setInt('leagueChange', 0);
  }

  // ── Günlük görevler ──
  void _questDay() {
    if (questDate == today) return;
    questDate = today;
    quest.clear();
    questClaimed = false;
  }

  void questAdd(String key, int v) {
    _questDay();
    quest[key] = (quest[key] ?? 0) + v;
  }

  void questMax(String key, int v) {
    _questDay();
    if (v > (quest[key] ?? 0)) quest[key] = v;
  }

  int questValue(String key) => questDate == today ? (quest[key] ?? 0) : 0;

  Future<void> claimQuestChest() async {
    _questDay();
    questClaimed = true;
    await _save();
    notifyListeners();
  }

  void noteCombo(int c) {
    if (c > bestCombo) bestCombo = c;
    questMax('combo', c);
  }

  /// Sandık / görev ödülü.
  Future<void> grant({int xp = 0, int freeze = 0, int goldHeart = 0, bool chest = false}) async {
    if (xp > 0) _addXp(xp);
    freezes = (freezes + freeze).clamp(0, maxFreezes).toInt();
    goldHearts = (goldHearts + goldHeart).clamp(0, maxGoldHearts).toInt();
    if (chest) chestsOpened++;
    await _save();
    notifyListeners();
  }

  /// Altın kalbi harcar; yoksa false.
  bool useGoldHeart() {
    if (goldHearts <= 0) return false;
    goldHearts--;
    _p?.setInt('goldHearts', goldHearts);
    return true;
  }

  /// 60 saniye turu bitti. Rekor kırıldıysa true döner.
  Future<bool> finishBlitz(int score, int gained) async {
    final record = score > blitzBest;
    if (record) blitzBest = score;
    questAdd('blitz', 1);
    await finishLesson('blitz', 0, gained, record: false);
    return record;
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
    _rollWeek();
    if (weekId != currentWeek) {
      weekId = currentWeek;
      weekXp = 0;
    }
    weekXp += gained;
    questAdd('xp', gained);
  }

  Future<void> finishLesson(String id, int starCount, int gained, {bool record = true}) async {
    _applyFreezes();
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
    pro = kIsWeb || storePro || pinPro;
    await _p?.setBool('pro', v);
    notifyListeners();
  }

  /// Gizli PIN: Pro'yu açar ya da kapatır. Yeni durumu döner.
  Future<bool> togglePinPro() async {
    pinPro = !pinPro;
    pro = kIsWeb || storePro || pinPro;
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
    variantsSeen.clear();
    atlasEver = false;
    freezes = 0;
    goldHearts = 0;
    bestCombo = 0;
    blitzBest = 0;
    chestsOpened = 0;
    league = 0;
    leagueChange = 0;
    lastWeekXp = 0;
    questDate = '';
    quest.clear();
    questClaimed = false;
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
    await p.setStringList('vseen', variantsSeen.toList());
    await p.setBool('atlasEver', atlasEver);
    await p.setInt('contentV', contentV);
    await p.setInt('freezes', freezes);
    await p.setInt('goldHearts', goldHearts);
    await p.setInt('bestCombo', bestCombo);
    await p.setInt('blitzBest', blitzBest);
    await p.setInt('chestsOpened', chestsOpened);
    await p.setInt('league', league);
    await p.setInt('leagueChange', leagueChange);
    await p.setInt('lastWeekXp', lastWeekXp);
    await p.setString('questDate', questDate);
    await p.setBool('questClaimed', questClaimed);
    await p.setStringList('quest', quest.entries.map((e) => '${e.key}:${e.value}').toList());
  }
}
