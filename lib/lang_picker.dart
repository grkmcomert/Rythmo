import 'package:flutter/material.dart';
import 'audio.dart';
import 'l10n.dart';
import 'reminders.dart';
import 'theme.dart';

/// Dil seçim penceresi: yayıma hazır diller kendi adıyla, arama kutusuyla. Seçilirse yeni kodu döner.
Future<String?> pickLanguage(BuildContext context) async {
  Audio.tap();
  final code = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _LangSheet(),
  );
  if (code == null || code == Lang.i.code) return null;
  await Lang.i.set(code);
  // Bildirim metinleri zamanlandıkları dilde kalır; yeni dilde yeniden kur.
  Reminders.schedule();
  return code;
}

/// Ayarlar ve karşılama ekranındaki dil düğmesi: dünya simgesi + etkin dilin adı.
class LangButton extends StatelessWidget {
  const LangButton({super.key, required this.onChanged, this.compact = false});
  final VoidCallback onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () async {
        if (await pickLanguage(context) != null) onChanged();
      },
      style: TextButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: C.ink,
        minimumSize: const Size(48, 48),
        padding: EdgeInsets.symmetric(horizontal: compact ? Space.sm : Space.md),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Corners.control), side: const BorderSide(color: C.line)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.language_rounded, color: C.heart, size: 20),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: Text(Lang.i.current.native, style: ts(14, 900, C.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const Icon(Icons.expand_more_rounded, color: C.inkSoft, size: 20),
      ]),
    );
  }
}

class _LangSheet extends StatefulWidget {
  const _LangSheet();
  @override
  State<_LangSheet> createState() => _LangSheetState();
}

class _LangSheetState extends State<_LangSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final cur = Lang.i.code;
    final q = _q.trim().toLowerCase();
    final list = kLangs.where((l) => q.isEmpty || l.native.toLowerCase().contains(q) || l.code.toLowerCase().contains(q)).toList();
    return Container(
      height: MediaQuery.of(context).size.height * .82,
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(Corners.pill))),
      child: Column(children: [
        const SizedBox(height: 12),
        Container(width: 44, height: 5, decoration: BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(3))),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.sm),
          child: Row(children: [
            const Icon(Icons.language_rounded, color: C.heart, size: 26),
            const SizedBox(width: 8),
            Expanded(child: Text(t('Dil', 'Language'), style: Txt.h2)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.sm),
          child: TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded, color: C.inkSoft),
              labelText: t('Ara', 'Search'),
              filled: true,
              fillColor: C.bg,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.line, width: 2)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.line, width: 2)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Corners.control), borderSide: const BorderSide(color: C.heartDark, width: 2)),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.of(context).padding.bottom),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final l = list[i];
              final on = l.code == cur;
              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => Navigator.of(context).pop(l.code),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                  decoration: BoxDecoration(color: on ? C.heartBg : Colors.transparent, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Expanded(
                      child: Text(
                        reviewingLocale(l.code) ? '${l.native} · β' : l.native,
                        style: ts(16.5, on ? 900 : 800, on ? C.heartDark : C.ink),
                        textDirection: l.rtl ? TextDirection.rtl : TextDirection.ltr,
                        textAlign: TextAlign.start,
                      ),
                    ),
                    if (on) const Icon(Icons.check_circle_rounded, color: C.heart, size: 24),
                  ]),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}
