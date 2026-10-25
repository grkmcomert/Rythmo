import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';
import 'state.dart';

class BoardEntry {
  BoardEntry(this.uid, this.name, this.xp, this.streak);
  final String uid, name;
  final int xp, streak;
}

/// Firebase: anonim giriş + Firestore ile sıralama (haftalık ve tüm zamanlar).
/// İnternet yoksa ya da Firebase hazır değilse uygulama normal çalışır, sadece sıralama boş kalır.
class Cloud {
  Cloud._();

  static bool ready = false;

  static String? get uid => ready ? FirebaseAuth.instance.currentUser?.uid : null;

  static Future<void> init() async {
    if (kIsWeb) return;
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
      ready = true;
      await sync();
    } catch (_) {
      ready = false;
    }
  }

  /// Yerel ilerlemeyi bulut sıralamasına yazar.
  static Future<void> sync() async {
    final id = uid;
    final p = Progress.i;
    if (id == null || p.name.length < 2 || p.xp <= 0) return;
    try {
      final db = FirebaseFirestore.instance;
      await db.collection('users').doc(id).set({
        'name': p.name,
        'xp': p.xp,
        'streak': p.shownStreak,
        'updated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (p.shownWeekXp > 0) {
        await db.collection('weeks').doc(p.currentWeek).collection('users').doc(id).set({
          'name': p.name,
          'xp': p.shownWeekXp,
          'streak': p.shownStreak,
          'updated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (_) {}
  }

  static CollectionReference<Map<String, dynamic>> _col(bool weekly) {
    final db = FirebaseFirestore.instance;
    return weekly ? db.collection('weeks').doc(Progress.i.currentWeek).collection('users') : db.collection('users');
  }

  /// İlk [limit] kişi. Hata olursa istisna fırlatır (ekran "tekrar dene" gösterir).
  /// Yalnızca testler (mağaza ekran görüntüleri) için örnek sıralama.
  @visibleForTesting
  static List<BoardEntry>? debugRows;

  static Future<List<BoardEntry>> top({required bool weekly, int limit = 50}) async {
    final fake = debugRows;
    if (fake != null) return fake;
    if (!ready) throw StateError('offline');
    final snap = await _col(weekly).orderBy('xp', descending: true).limit(limit).get();
    return snap.docs.map((d) {
      final m = d.data();
      return BoardEntry(d.id, (m['name'] ?? '?') as String, (m['xp'] ?? 0) as int, (m['streak'] ?? 0) as int);
    }).toList();
  }

  /// Kendi sıran (1 tabanlı). Henüz XP'n yoksa null.
  static Future<int?> myRank({required bool weekly}) async {
    final p = Progress.i;
    final mine = weekly ? p.shownWeekXp : p.xp;
    final fake = debugRows;
    if (fake != null) return fake.where((e) => e.xp > mine).length + 1;
    if (!ready || mine <= 0) return null;
    final c = await _col(weekly).where('xp', isGreaterThan: mine).count().get();
    return (c.count ?? 0) + 1;
  }

  /// Sıralamadaki kayıtlarını siler (ilerleme sıfırlanırken ya da kullanıcı isteyince).
  static Future<void> deleteMine() async {
    final id = uid;
    if (id == null) return;
    try {
      final db = FirebaseFirestore.instance;
      await db.collection('weeks').doc(Progress.i.currentWeek).collection('users').doc(id).delete();
      await db.collection('users').doc(id).delete();
    } catch (_) {}
  }
}
