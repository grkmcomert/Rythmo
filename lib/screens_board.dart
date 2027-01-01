import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'audio.dart';
import 'cloud.dart';
import 'course.dart';
import 'l10n.dart';
import 'mascot.dart';
import 'names.dart';
import 'screens_game.dart';
import 'screens_pro.dart';
import 'state.dart';
import 'theme.dart';

/// Sıralama: haftalık ve tüm zamanlar.
class BoardPage extends StatefulWidget {
  const BoardPage({super.key, required this.active});
  final bool active;

  @override
  State<BoardPage> createState() => _BoardPageState();
}

class _BoardPageState extends State<BoardPage> {
  bool _weekly = true;
  bool _loading = false;
  bool _failed = false;
  List<BoardEntry> _rows = const [];
  int? _myRank;

  /// Liste önbellekten (açılışta önden yüklenen ya da son bilinen) geldiyse hemen gösterilir.
  bool get _loadedOnce => Cloud.cachedRows(_weekly) != null;

  @override
  void initState() {
    super.initState();
    _fromCache();
    Cloud.boardVersion.addListener(_onBoard);
    if (widget.active) _load();
  }

  @override
  void dispose() {
    Cloud.boardVersion.removeListener(_onBoard);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant BoardPage old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _load();
  }

  void _fromCache() {
    _rows = Cloud.cachedRows(_weekly) ?? const [];
    _myRank = Cloud.cachedRank(_weekly);
  }

  void _onBoard() {
    if (!mounted) return;
    setState(_fromCache);
  }

  Future<void> _load() async {
    if (kIsWeb || _loading) return;
    final weekly = _weekly;
    setState(() {
      _loading = true;
      _failed = false;
    });
    // Önce kendi puanını yaz (kısa sürede bitmezse bekleme), sonra listeyi tazele.
    try {
      await Cloud.sync().timeout(const Duration(seconds: 4));
    } catch (_) {}
    final ok = await Cloud.refreshBoard(weekly);
    if (!mounted || weekly != _weekly) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _fromCache();
      _loading = false;
      _failed = !ok;
    });
  }

  Future<void> _report(BoardEntry e) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('Bu adı bildirmek istiyor musun?', 'Report this name?')),
        content: Text('${e.name}\n\n${t('Bu oyuncu artık sıralamanda görünmez.', 'You won’t see this player on your leaderboard anymore.')}'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(t('Vazgeç', 'Cancel'))),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(t('Bildir ve gizle', 'Report and hide'))),
        ],
      ),
    );
    if (yes == true) await Cloud.report(e);
  }

  void _pick(bool weekly) {
    if (_weekly == weekly) return;
    Audio.tap();
    setState(() {
      _weekly = weekly;
      _loading = false;
      _failed = false;
      _fromCache();
    });
    _load();
  }

  Widget _tab(String label, bool on, VoidCallback tap) => Expanded(
    child: Semantics(
      selected: on,
      child: TextButton(
        onPressed: tap,
        style: TextButton.styleFrom(
          foregroundColor: on ? C.heartDark : C.englishName,
          backgroundColor: on ? C.heartBg : Colors.white,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Corners.control)),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) {
        final p = Progress.i;
        final mine = _weekly ? p.shownWeekXp : p.xp;
        return RefreshIndicator(
          color: C.heart,
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.xl),
            children: [
              Row(children: [
                const Sticker('m_trophy', size: 64, float: true),
                const SizedBox(width: 8),
                Expanded(child: Text(kIsWeb ? t('İlerlemem', 'My progress') : t('Sıralama', 'Leaderboard'), style: Txt.h1)),
                if (!kIsWeb) IconButton(
                  onPressed: _loading ? null : _load,
                  icon: const Icon(Icons.refresh_rounded, color: C.inkSoft, size: 28),
                ),
              ]),
              const SizedBox(height: Space.sm),
              Container(
                padding: const EdgeInsets.all(Space.xs),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Corners.card)),
                child: Row(children: [
                  _tab(t('Bu hafta', 'This week'), _weekly, () => _pick(true)),
                  _tab(t('Tüm zamanlar', 'All time'), !_weekly, () => _pick(false)),
                ]),
              ),
              const SizedBox(height: 14),
              if (_weekly) ...[const LeagueCard(), const SizedBox(height: 14)],
              Panel(
                raised: false,
                radius: Corners.card,
                color: C.heartBg,
                border: const Color(0xFFFFC3CF),
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: Row(children: [
                  const Pulsi(size: 54, animate: false, limbs: false),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.name.isEmpty ? '-' : p.name, style: ts(17, 900, C.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(
                        kIsWeb ? t('Bu tarayıcıda kazandığın XP', 'XP earned in this browser') : _myRank != null ? t('Sıran: {0}', 'Your rank: {0}', [_myRank]) : (mine <= 0 ? t('Henüz XP kazanmadın', 'No XP yet') : (_failed ? '-' : '...')),
                        style: ts(13.5, 800, C.heartDark),
                      ),
                    ]),
                  ),
                  Text('$mine XP', style: ts(18, 900, C.heartDark)),
                  // Ücretsiz bölümler bitene kadar kilit simgesi gösterilmez (Pro belli edilmez).
                  if (p.pro || proHintsVisible)
                    IconButton(
                      tooltip: t('Adını değiştir', 'Change name'),
                      onPressed: () async {
                        if (await changeName(context)) _load();
                      },
                      icon: Icon(p.pro ? Icons.edit_rounded : Icons.lock_rounded, color: C.heartDark, size: 22),
                    ),
                ]),
              ),
              const SizedBox(height: 14),
              if (kIsWeb)
                Text(t('İlerlemen bu tarayıcıda saklanır.', 'Your progress is saved in this browser.'), style: Txt.small)
              else if (_loading && !_loadedOnce)
                const Padding(padding: EdgeInsets.symmetric(vertical: 50), child: Center(child: CircularProgressIndicator(color: C.heart)))
              else if (_failed && !_loadedOnce)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(children: [
                    const Sticker('m_sad', size: 130),
                    const SizedBox(height: 8),
                    Text(
                      t('Sıralama yüklenemedi. İnternet bağlantını kontrol edip tekrar dene.', 'The leaderboard could not be loaded. Check your connection and try again.'),
                      style: Txt.bodySoft,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    PuffButton(expand: false, onTap: _load, child: Text(t('TEKRAR DENE', 'TRY AGAIN'))),
                  ]),
                )
              else if (_rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Column(children: [
                    const Sticker('m_sleep', size: 130, float: true),
                    const SizedBox(height: 8),
                    Text(t('Sıralamada henüz kimse yok. Bir ders tamamlayarak ilk sıraya yerleşebilirsin.', 'No one here yet. Finish a lesson and be the first!'), style: Txt.bodySoft, textAlign: TextAlign.center),
                  ]),
                )
              else ...[
                if (_failed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(children: [
                      const Icon(Icons.cloud_off_rounded, size: 18, color: C.inkSoft),
                      const SizedBox(width: 6),
                      Expanded(child: Text(t('Çevrimdışısın. Son kaydedilen sıralama gösteriliyor.', 'You’re offline. Showing the last saved leaderboard.'), style: Txt.small)),
                    ]),
                  ),
                for (var i = 0; i < _rows.length; i++)
                  GestureDetector(
                    onLongPress: _rows[i].uid == Cloud.uid ? null : () => _report(_rows[i]),
                    child: _Row(rank: i + 1, e: _rows[i], me: _rows[i].uid == Cloud.uid),
                  ),
                Text(t('Uygunsuz bir adı bildirmek için üzerine basılı tut.', 'Press and hold a name to report it.'), style: Txt.small, textAlign: TextAlign.center),
              ],
              if (_weekly && !kIsWeb) ...[
                const SizedBox(height: 10),
                Text(t('Haftalık sıralama ve ligler her pazartesi sıfırlanır.', 'The weekly board and leagues reset every Monday.'), style: Txt.small, textAlign: TextAlign.center),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.rank, required this.e, required this.me});
  final int rank;
  final BoardEntry e;
  final bool me;

  @override
  Widget build(BuildContext context) {
    final podium = rank <= 3;
    final c = rank == 1 ? C.sun : (rank == 2 ? const Color(0xFFB8C2D4) : const Color(0xFFE09A5B));
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Panel(
        color: me ? C.heartBg : Colors.white,
        border: me ? C.heart : C.line,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          SizedBox(
            width: 38,
            child: podium
                ? Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                    child: Text('$rank', style: ts(16, 900, Colors.white, 1)),
                  )
                : Text('$rank', style: ts(17, 900, C.inkSoft), textAlign: TextAlign.center),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(e.name, style: ts(16.5, 900, C.ink, 1.15), maxLines: 1, overflow: TextOverflow.ellipsis)),
                if (e.pro) ...[const SizedBox(width: 6), const ProTag(small: true)],
              ]),
              if (e.streak > 0)
                Row(children: [
                  const Icon(Icons.local_fire_department_rounded, color: C.orange, size: 16),
                  const SizedBox(width: 2),
                  Text(enForm(t('{0} gün', '{0} days', [e.streak]), e.streak, one: '1 day'), style: ts(12.5, 800, C.orangeDark)),
                ]),
            ]),
          ),
          Text('${e.xp} XP', style: ts(16.5, 900, C.sunDark)),
        ]),
      ),
    );
  }
}
