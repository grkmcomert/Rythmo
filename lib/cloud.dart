import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'l10n.dart';
import 'protocols.dart';
import 'state.dart';
import 'usage.dart';

class BoardEntry {
  BoardEntry(this.uid, this.name, this.xp, this.streak, {this.pro = false});
  final String uid, name;
  final int xp, streak;
  final bool pro;

  String encode() => [uid, xp, streak, pro ? 1 : 0, name].join('|');

  static BoardEntry? decode(String s) {
    final parts = s.split('|');
    if (parts.length < 5) return null;
    return BoardEntry(
      parts[0],
      parts.sublist(4).join('|'),
      int.tryParse(parts[1]) ?? 0,
      int.tryParse(parts[2]) ?? 0,
      pro: parts[3] == '1',
    );
  }
}

/// Firebase: anonim giriş + Firestore ile sıralama (haftalık ve tüm zamanlar).
/// İnternet yoksa ya da Firebase hazır değilse uygulama normal çalışır; sıralama son bilinen hâliyle
/// (önbellekten) gösterilir.
///
/// Not: Firestore'da çevrimdışıyken yazma/silme Future'ı sunucu onayı gelene kadar TAMAMLANMAZ
/// (yazma yerel kuyruğa alınır, bağlantı gelince kendiliğinden gider). Bu yüzden her ağ çağrısı
/// zaman aşımıyla beklenir; yoksa sıralama ekranı ve "ilerlemeyi sıfırla" sonsuza dek takılır.
class Cloud {
  Cloud._();

  static bool ready = false;
  static Future<bool>? _connecting;
  static DateTime? _lastConnectTry;

  static const _net = Duration(seconds: 8);
  static const _write = Duration(seconds: 6);

  static String? get uid => ready ? FirebaseAuth.instance.currentUser?.uid : null;

  /// Bağlantı yalnızca uygulama [init] ile başlatıldıysa kurulur (testlerde Firebase'e dokunulmaz).
  static bool _started = false;

  static Future<void> init() async {
    if (kIsWeb) return;
    _started = true;
    await _loadBoardCache();
    _watchProgress();
    if (await _ensure()) {
      // Sıralama açılışta arka planda önden yüklenir; beklenmez, açılışı geciktirmez.
      await sync();
      unawaited(prefetch());
    }
  }

  /// Firebase'i başlatır ve anonim oturum açar. Açılışta çevrimdışıysa sonradan (en çok 20 sn'de bir) yeniden dener.
  static Future<bool> _ensure() {
    if (kIsWeb || !_started) return Future.value(false);
    if (ready) return Future.value(true);
    final running = _connecting;
    if (running != null) return running;
    final last = _lastConnectTry;
    if (last != null && DateTime.now().difference(last) < const Duration(seconds: 20)) return Future.value(false);
    _lastConnectTry = DateTime.now();
    final f = _connect();
    _connecting = f;
    f.whenComplete(() => _connecting = null);
    return f;
  }

  static Future<bool> _connect() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform).timeout(_net);
      }
      unawaited(Usage.i.firebaseReady());
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously().timeout(_net);
      }
      ready = FirebaseAuth.instance.currentUser != null;
    } catch (_) {
      ready = false;
    }
    return ready;
  }

  // ── Otomatik eşitleme: XP / ad değişince (sınav, günün ritmi, vaka dersi dahil) kısa bir gecikmeyle yazılır ──
  static bool _watching = false;
  static Timer? _debounce;
  static String _lastSeen = '';

  static void _watchProgress() {
    if (_watching) return;
    _watching = true;
    _lastSeen = _progressKey;
    Progress.i.addListener(() {
      final k = _progressKey;
      if (k == _lastSeen) return;
      _lastSeen = k;
      _debounce?.cancel();
      _debounce = Timer(const Duration(seconds: 2), () => sync());
    });
  }

  static String get _progressKey {
    final p = Progress.i;
    return '${p.name}|${p.xp}|${p.shownWeekXp}|${p.pro}';
  }

  static Future<void>? _syncing;
  static bool _syncAgain = false;

  /// Yerel ilerlemeyi bulut sıralamasına yazar. Aynı anda ikinci çağrı birinciyi bekler.
  static Future<void> sync() {
    final running = _syncing;
    if (running != null) {
      _syncAgain = true;
      return running;
    }
    final f = _syncInner();
    _syncing = f;
    f.whenComplete(() => _syncing = null);
    return f;
  }

  static Future<void> _syncInner() async {
    do {
      _syncAgain = false;
      try {
        await _syncBody();
      } catch (_) {}
    } while (_syncAgain);
  }

  static Future<void> _syncBody() async {
    if (!await _ensure()) return;
    final id = uid;
    final p = Progress.i;
    if (id == null) return;
    await _syncPlayer(id);
    if (p.boardHidden) {
      await _hideFromBoard(id);
      return;
    }
    await _setHiddenDone(false);
    // İlerleme sıfırlanırken silme başarısız olduysa (çevrimdışı) önce onu bitir: kurallar XP'nin
    // azalmasına izin vermediği için eski kayıt durdukça yeni (düşük) XP hiç yazılamaz.
    if (!await _flushPendingDelete(id)) return;
    if (p.name.length < 2 || p.xp <= 0) return;
    try {
      final db = FirebaseFirestore.instance;
      final writes = <Future<void>>[
        db.collection('users').doc(id).set({
          'name': p.name,
          'xp': p.xp,
          'streak': p.shownStreak,
          'pro': p.pro,
          'updated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true)),
        if (p.shownWeekXp > 0)
          db.collection('weeks').doc(p.currentWeek).collection('users').doc(id).set({
            'name': p.name,
            'xp': p.shownWeekXp,
            'streak': p.shownStreak,
            'pro': p.pro,
            'updated': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true)),
      ];
      // Çevrimdışıyken yazmalar yerel kuyrukta kalır ve bağlantı gelince gider; burada sadece beklemeyi keseriz.
      await Future.wait(writes).timeout(_write);
    } catch (_) {}
  }

  static Future<void> _syncPlayer(String id) async {
    final p = Progress.i;
    final prefs = await SharedPreferences.getInstance();
    final ref = FirebaseFirestore.instance.collection('players').doc(id);
    final key = 'playerSync.$id';
    final saved = prefs.getString(key);
    var baseline = saved == null ? <String, dynamic>{} : jsonDecode(saved) as Map<String, dynamic>;
    final doc = await ref.get(const GetOptions(source: Source.server)).timeout(_net);
    Future<void> accept(Map<String, dynamic> fields) async {
      final edits = playerEdits(fields, baseline, _editable(_playerData(prefs)));
      if (edits.isNotEmpty) {
        final xp = p.xp, weekly = p.shownWeekXp;
        final language = edits.remove('lang');
        if (language is String) await Lang.i.set(language);
        final protocol = edits.remove('protocol');
        if (protocol is String) await p.setProtocol(protocol);
        if (edits.containsKey('lessons')) edits['lessons'] = jsonDecode(edits['lessons']);
        if (edits.containsKey('rhythmStats')) edits['rhythmStats'] = jsonDecode(edits['rhythmStats']);
        await p.adminApply(edits);
        if (p.xp < xp || p.shownWeekXp < weekly) {
          await prefs.setString(_pendingKey, p.currentWeek);
        }
      }
      baseline = fields;
      await prefs.setString(key, jsonEncode(fields));
    }

    await accept(_editable(doc.data()));
    await _checkAdmin(id);
    // Firestore retries this callback if the console edits the document mid-sync.
    // Apply local changes only after the transaction has finished.
    while (true) {
      final data = _playerData(prefs);
      final newer = await FirebaseFirestore.instance.runTransaction<Map<String, dynamic>?>((tx) async {
        final live = _editable((await tx.get(ref)).data());
        if (!mapEquals(live, baseline)) return live;
        tx.set(ref, data, SetOptions(mergeFields: data.keys.toList()));
        return null;
      }, timeout: _net);
      if (newer == null) {
        await prefs.setString(key, jsonEncode(_editable(data)));
        break;
      }
      await accept(newer);
    }
  }

  // ── Yönetim: oyuncu kaydı (players/{uid}) ve elle düzenleme (grants/{uid}) ── Ayrıntı: ADMIN.md
  //
  // players/{uid}: düzenlenebilir ilerleme alanları ve bunlardan hesaplanan özet.
  // grants/{uid}: yalnızca konsoldan yazılır. Kalıcı alanlar her eşitlemede uygulanır:
  //   pro (bool), until (timestamp), hearts (int), unlimitedHearts (bool), hidden (bool).
  //   Tek seferlik düzenleme: `set` haritası + `rev` sayısı. `rev` cihazda son uygulanandan büyükse `set` bir kez uygulanır.

  static const _adminRevKey = 'adminRevApplied';
  static const _hiddenDoneKey = 'boardHiddenDone';

  /// Bağlantı hatasında ya da yalnızca önbellekten okunabildiyse son bilinen durum korunur.
  static Future<void> _checkAdmin(String id) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('grants').doc(id).get().timeout(_net);
      if (doc.metadata.isFromCache) return;
      final m = doc.data() ?? const <String, dynamic>{};
      final p = Progress.i;
      var on = m['pro'] == true;
      final until = m['until'];
      if (on && until is Timestamp && until.toDate().isBefore(DateTime.now())) on = false;
      await p.setGrantPro(on);
      final hearts = m['hearts'];
      await p.setAdminLive(
        hearts: hearts is num ? hearts.toInt() : 0,
        unlimitedHearts: m['unlimitedHearts'] == true,
        hidden: m['hidden'] == true,
      );
      final rev = m['rev'];
      final set = m['set'];
      if (rev is num && set is Map) {
        final prefs = await SharedPreferences.getInstance();
        if (rev.toInt() > (prefs.getInt(_adminRevKey) ?? 0)) {
          final xpBefore = p.xp, weekBefore = p.shownWeekXp;
          await p.adminApply(Map<String, dynamic>.from(set));
          await prefs.setInt(_adminRevKey, rev.toInt());
          // Kurallar sıralamada XP'nin düşmesine izin vermez: düştüyse eski kayıt silinip yeniden yazılır.
          if (p.xp < xpBefore || p.shownWeekXp < weekBefore || set['resetProgress'] == true) {
            await prefs.setString(_pendingKey, p.currentWeek);
          }
        }
      }
    } catch (_) {}
  }

  static const _numbers = {
    'xp', 'weekXp', 'todayXp', 'streak', 'bestStreak', 'league', 'freezes',
    'goldHearts', 'blitzBest', 'bestCombo', 'chestsOpened',
  };

  static Map<String, dynamic> _editable(Map<String, dynamic>? data) {
    if (data == null) return {};
    final lessons = data['lessons'];
    final stats = data['rhythmStats'];
    final sortedStats = stats is Map ? (stats.keys.whereType<String>().toList()..sort()) : <String>[];
    return {
      if (lessons is List && lessons.every((v) => v is String && RegExp(r'^.+:[1-3]$').hasMatch(v)))
        'lessons': jsonEncode(lessons.cast<String>().toList()..sort()),
      if (stats is Map && sortedStats.every((k) => stats[k] is Map && stats[k]['ok'] is int && stats[k]['wrong'] is int))
        'rhythmStats': jsonEncode({for (final k in sortedStats) k: [stats[k]['ok'], stats[k]['wrong']]}),
      if (kLangs.any((l) => l.code == data['lang'])) 'lang': data['lang'],
      if (isProtocolValue(data['protocol'])) 'protocol': data['protocol'],
      for (final k in _numbers)
        if (data[k] is int && data[k] >= 0) k: data[k],
      if (data['name'] is String && (data['name'] as String).trim().length >= 2) 'name': data['name'],
      if (data['week'] is String) 'week': data['week'],
      if (data['day'] is String) 'day': data['day'],
      if (data['lastStudyDay'] is String) 'lastStudyDay': data['lastStudyDay'],
    };
  }

  @visibleForTesting
  static Map<String, dynamic> playerEdits(Map<String, dynamic> remote,
      Map<String, dynamic> baseline, Map<String, dynamic> local) {
    final edits = <String, dynamic>{
      for (final k in [..._numbers, 'name', 'lessons', 'rhythmStats', 'lang', 'protocol'])
        if (remote.containsKey(k) && remote[k] != baseline[k] && remote[k] != local[k]) k: remote[k],
    };
    if (remote['week'] != local['week']) {
      edits.remove('weekXp');
      if (baseline.isEmpty) edits.remove('league');
    }
    if (remote['day'] != local['day'] && (remote['day'] != null || remote['lastStudyDay'] != local['day'])) {
      edits.remove('todayXp');
    }
    if (baseline.isEmpty && remote['lastStudyDay'] != null && remote['lastStudyDay'] != '' &&
        local['streak'] == 0 && remote['lastStudyDay'] == local['lastStudyDay'] &&
        (DateTime.tryParse(remote['lastStudyDay'])?.isBefore(DateTime.now().subtract(const Duration(days: 2))) ?? false)) {
      // The legacy snapshot predates today's streak expiry or freeze consumption.
      edits.remove('streak');
    }
    return edits;
  }

  static Map<String, dynamic> _playerData(SharedPreferences prefs) {
    final p = Progress.i;
    final lessons = p.stars.entries.map((e) => '${e.key}:${e.value}').toList()..sort();
    return {
      'name': p.name,
      'xp': p.xp,
      'level': p.level,
      'weekXp': p.shownWeekXp,
      'week': p.currentWeek,
      'day': p.today,
      'todayXp': p.todayXp,
      'streak': p.shownStreak,
      'bestStreak': p.bestStreak,
      'lastStudyDay': p.lastDay,
      'league': p.league,
      'freezes': p.freezes,
      'goldHearts': p.goldHearts,
      'blitzBest': p.blitzBest,
      'bestCombo': p.bestCombo,
      'chestsOpened': p.chestsOpened,
      'lessonsDone': p.doneCount,
      'perfectLessons': p.perfectCount,
      'lessons': lessons,
      'rhythmStats': {
        for (final e in p.stats.entries) e.key: {'ok': e.value[0], 'wrong': e.value[1]},
      },
      'reviewDue': p.reviewDue.length,
      'pro': p.pro,
      'proSource': {'store': p.storePro, 'grant': p.grantPro, 'pin': p.pinPro},
      'lessonHearts': p.lessonHearts,
      'unlimitedHearts': p.unlimitedHearts,
      'boardHidden': p.boardHidden,
      'adminRevApplied': prefs.getInt(_adminRevKey) ?? 0,
      'lang': Lang.i.code,
      'platform': defaultTargetPlatform.name,
      'reminders': p.reminders,
      'protocol': p.protocol,
      'lastSeen': FieldValue.serverTimestamp(),
    };
  }

  static Future<void> _setHiddenDone(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    if ((prefs.getBool(_hiddenDoneKey) ?? false) != v) await prefs.setBool(_hiddenDoneKey, v);
  }

  /// Gizlenen kullanıcının sıralama kayıtlarını bir kez siler.
  static Future<void> _hideFromBoard(String id) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_hiddenDoneKey) ?? false) return;
    await prefs.setString(_pendingKey, Progress.i.currentWeek);
    if (await _flushPendingDelete(id)) await prefs.setBool(_hiddenDoneKey, true);
  }

  static CollectionReference<Map<String, dynamic>> _col(bool weekly) {
    final db = FirebaseFirestore.instance;
    return weekly ? db.collection('weeks').doc(Progress.i.currentWeek).collection('users') : db.collection('users');
  }

  /// Yalnızca testler (mağaza ekran görüntüleri) için örnek sıralama.
  @visibleForTesting
  static List<BoardEntry>? debugRows;

  /// İlk [limit] kişi, sunucudan. Hata ya da çevrimdışıysa istisna fırlatır.
  static Future<List<BoardEntry>> top({required bool weekly, int limit = 50}) async {
    final fake = debugRows;
    if (fake != null) return fake;
    if (!await _ensure()) throw StateError('offline');
    final snap = await _col(weekly).orderBy('xp', descending: true).limit(limit).get(const GetOptions(source: Source.server)).timeout(_net);
    return snap.docs.map((d) {
      final m = d.data();
      final name = m['name'];
      final xp = m['xp'];
      final streak = m['streak'];
      return BoardEntry(
        d.id,
        name is String ? name : '?',
        xp is num ? xp.toInt() : 0,
        streak is num ? streak.toInt() : 0,
        pro: m['pro'] == true,
      );
    }).toList();
  }

  /// Kendi sıran (1 tabanlı). Henüz XP'n yoksa null.
  static Future<int?> myRank({required bool weekly}) async {
    final p = Progress.i;
    final mine = weekly ? p.shownWeekXp : p.xp;
    final fake = debugRows;
    if (fake != null) return fake.where((e) => e.xp > mine).length + 1;
    if (mine <= 0 || !await _ensure()) return null;
    final c = await _col(weekly).where('xp', isGreaterThan: mine).count().get().timeout(_net);
    return (c.count ?? 0) + 1;
  }

  // ── Sıralama önbelleği: açılışta önden yüklenir, diske de yazılır (çevrimdışı açılışta son liste görünür) ──

  /// Sıralama verisi değişince artar; ekran bunu dinler.
  static final ValueNotifier<int> boardVersion = ValueNotifier(0);
  static final Map<bool, List<BoardEntry>> _rows = {};
  static final Map<bool, int?> _ranks = {};
  static final Map<bool, DateTime> _fetched = {};
  static Future<void>? _prefetching;

  /// Kullanıcının bildirip gizlediği oyuncular (bu cihazda).
  static final Set<String> _blocked = {};
  static const _blockedKey = 'blockedPlayers';

  static List<BoardEntry>? cachedRows(bool weekly) => _rows[weekly]?.where((e) => !_blocked.contains(e.uid)).toList();

  /// Uygunsuz adı bildirir ve o oyuncuyu bu cihazda gizler. Bildirim, sunucuda bildirenin
  /// kendi players/{uid} belgesindeki `reports` listesine yazılır (bakılacak yer: ADMIN.md).
  static Future<void> report(BoardEntry e) async {
    _blocked.add(e.uid);
    boardVersion.value++;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_blockedKey, _blocked.toList());
      final id = uid;
      if (id == null) return;
      await FirebaseFirestore.instance.collection('players').doc(id).set({
        'reports': FieldValue.arrayUnion([{'target': e.uid, 'name': e.name}]),
      }, SetOptions(merge: true)).timeout(_write);
    } catch (_) {}
  }
  static int? cachedRank(bool weekly) => _ranks[weekly];
  static DateTime? fetchedAt(bool weekly) => _fetched[weekly];

  static String _cacheKey(bool weekly) => weekly ? 'boardW' : 'boardA';

  static Future<void> _loadBoardCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _blocked.addAll(prefs.getStringList(_blockedKey) ?? const []);
      for (final weekly in const [true, false]) {
        final list = prefs.getStringList(_cacheKey(weekly));
        if (list == null || list.length < 2) continue;
        // İlk satır: kaydedildiği hafta ve zaman. Haftalık liste yeni haftada geçersizdir.
        final head = list.first.split('|');
        if (head.length != 2) continue;
        if (weekly && head[0] != Progress.i.currentWeek) continue;
        final at = int.tryParse(head[1]);
        _rows[weekly] = list.skip(1).map(BoardEntry.decode).whereType<BoardEntry>().toList();
        if (at != null) _fetched[weekly] = DateTime.fromMillisecondsSinceEpoch(at);
      }
      boardVersion.value++;
    } catch (_) {}
  }

  static Future<void> _saveBoardCache(bool weekly) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rows = _rows[weekly] ?? const <BoardEntry>[];
      final at = _fetched[weekly]?.millisecondsSinceEpoch ?? 0;
      await prefs.setStringList(_cacheKey(weekly), ['${Progress.i.currentWeek}|$at', for (final e in rows) e.encode()]);
    } catch (_) {}
  }

  /// Bir sıralamayı sunucudan tazeler. Başarılıysa true; hata olursa önbellek olduğu gibi kalır.
  static Future<bool> refreshBoard(bool weekly) async {
    try {
      final rows = await top(weekly: weekly);
      int? rank;
      try {
        rank = await myRank(weekly: weekly);
      } catch (_) {
        rank = _ranks[weekly];
      }
      _rows[weekly] = rows;
      _ranks[weekly] = rank;
      _fetched[weekly] = DateTime.now();
      boardVersion.value++;
      unawaited(_saveBoardCache(weekly));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// İki sıralamayı da arka planda önden yükler (açılışta ve uygulama öne gelince). Son 60 sn'de yüklendiyse atlar.
  static Future<void> prefetch({bool force = false}) {
    if (kIsWeb) return Future.value();
    final running = _prefetching;
    if (running != null) return running;
    if (!force) {
      final w = _fetched[true], a = _fetched[false];
      final fresh = DateTime.now().subtract(const Duration(seconds: 60));
      if (w != null && a != null && w.isAfter(fresh) && a.isAfter(fresh)) return Future.value();
    }
    final f = Future.wait([refreshBoard(true), refreshBoard(false)]).then((_) {});
    _prefetching = f;
    f.whenComplete(() => _prefetching = null);
    return f;
  }

  /// Sıralamadaki kayıtlarını siler (ilerleme sıfırlanırken ya da kullanıcı isteyince).
  static const _pendingKey = 'cloudDeletePending';

  static Future<void> deleteMine() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pendingKey, Progress.i.currentWeek);
    for (final weekly in const [true, false]) {
      _rows[weekly]?.removeWhere((e) => e.uid == uid);
      _ranks[weekly] = null;
      unawaited(_saveBoardCache(weekly));
    }
    boardVersion.value++;
    final id = uid;
    if (id == null) return; // Firebase hazır değil: bir sonraki sync'te silinir.
    await _flushPendingDelete(id);
  }

  /// Bekleyen silme varsa yapar. true: bekleyen iş kalmadı.
  static Future<bool> _flushPendingDelete(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final week = prefs.getString(_pendingKey);
    if (week == null) return true;
    try {
      final db = FirebaseFirestore.instance;
      await Future.wait([
        db.collection('weeks').doc(week).collection('users').doc(id).delete(),
        if (week != Progress.i.currentWeek) db.collection('weeks').doc(Progress.i.currentWeek).collection('users').doc(id).delete(),
        db.collection('users').doc(id).delete(),
      ]).timeout(_write);
      await prefs.remove(_pendingKey);
      return true;
    } catch (_) {
      // Çevrimdışı: silmeler Firestore kuyruğunda bekliyor; işaret kalır, sonraki sync tekrar dener.
      return false;
    }
  }
}
