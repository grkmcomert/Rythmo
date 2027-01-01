import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'app_update.dart';
import 'l10n.dart';
import 'mascot.dart';
import 'theme.dart';

/// Açılışta güncelleme inerken görünür; bitince uygulamayı yeniden başlatır.
class UpdateScreen extends StatefulWidget {
  const UpdateScreen({super.key, required this.update, required this.onContinue});
  final AppUpdate update;

  /// Güncelleme olmadan uygulamaya geçer.
  final VoidCallback onContinue;

  @override
  State<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends State<UpdateScreen> {
  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    await widget.update.run();
    if (widget.update.phase == UpdatePhase.done) {
      // "Tamamlandı" yazısı okunacak kadar görünsün.
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      try {
        await widget.update.restart();
        // Yeniden başlatma bu süreci kapatır; buraya gelindiyse olmamıştır, uygulama açılsın.
        await Future<void>.delayed(const Duration(seconds: 3));
      } catch (_) {}
    }
    if (mounted) widget.onContinue();
  }

  String _left(int bytes) {
    final mb = (bytes / (1024 * 1024)).clamp(.1, double.infinity);
    final locale = Intl.verifiedLocale(Lang.i.code.replaceAll('-', '_'), NumberFormat.localeExists, onFailure: (_) => 'en');
    return t('{0} MB kaldı', '{0} MB left', [NumberFormat('0.0', locale).format(mb)]);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFF7A90), Color(0xFFE02F58)]),
          ),
          child: SafeArea(
            child: ListenableBuilder(
              listenable: widget.update,
              builder: (context, _) {
                final done = widget.update.phase == UpdatePhase.done;
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 380),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Pulsi(size: 200, mood: done ? PulsiMood.cheer : PulsiMood.happy),
                        const SizedBox(height: 22),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          child: Column(key: ValueKey(done), mainAxisSize: MainAxisSize.min, children: done ? _done() : _loading()),
                        ),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _texts(String title, String sub) => [
        Text(title, textAlign: TextAlign.center, style: ts(28, 900, Colors.white)),
        const SizedBox(height: 6),
        Text(sub, textAlign: TextAlign.center, style: ts(17, 700, const Color(0xE6FFFFFF))),
        const SizedBox(height: 26),
      ];

  List<Widget> _loading() {
    final total = widget.update.totalBytes, got = widget.update.doneBytes;
    final known = total != null && got != null;
    return [
      ..._texts(t('Güncelleme yapılıyor', 'Updating the app'), t('Lütfen biraz bekle.', 'Just a moment, please.')),
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: known ? got / total : 0),
        duration: const Duration(milliseconds: 300),
        builder: (_, v, __) => LinearProgressIndicator(
          value: known ? v : null,
          minHeight: 16,
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
          backgroundColor: const Color(0x40FFFFFF),
        ),
      ),
      const SizedBox(height: 16),
      SizedBox(
        height: 26,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 3, strokeCap: StrokeCap.round, color: Colors.white, backgroundColor: Color(0x40FFFFFF))),
          if (known && got < total) ...[
            const SizedBox(width: 10),
            Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(_left(total - got), style: ts(16, 800, Colors.white)))),
          ],
        ]),
      ),
    ];
  }

  List<Widget> _done() => [
        ..._texts(t('Güncelleme tamamlandı', 'Update complete'), t('Uygulama yeniden başlatılıyor…', 'Restarting the app…')),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, size: 40, color: C.mintDark),
          ),
        ),
      ];
}
