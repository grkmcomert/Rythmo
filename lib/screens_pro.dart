import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart' hide Store;
import 'package:url_launcher/url_launcher.dart';
import 'audio.dart';
import 'badges.dart';
import 'config.dart';
import 'course.dart';
import 'l10n.dart';
import 'mascot.dart';
import 'rhythms.dart';
import 'rhythm_name.dart';
import 'screens_lesson.dart';
import 'state.dart';
import 'store.dart';
import 'theme.dart';

const _gold = Color(0xFFFFC53D);
const _goldDark = Color(0xFFE5A100);
const _goldInk = Color(0xFF3A2A00);

Future<void> openPaywall(BuildContext context) {
  Audio.tap();
  // Fiyatlar her açılışta mağazadan tazelenir: App Store'da yapılan fiyat değişikliği ya da indirim hemen görünsün.
  Store.i.refresh();
  return Navigator.of(context).push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => const PaywallScreen()));
}

Future<void> openLink(String url) async {
  if (url.isEmpty) return;
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {}
}

/// [value] tutarını mağazanın verdiği [priceString] biçiminde yazar: para simgesi, yeri ve ondalık ayırıcı korunur.
/// "₺499,99" + 41.666 → "₺41,67"; "$29.99" + 2.499 → "$2.50"; "¥3,000" + 250 → "¥250". Çözülemezse "41.67 TRY".
String priceLike(String priceString, double value, String currencyCode) {
  final m = RegExp(r'\d[\d.,\s  ]*').firstMatch(priceString);
  if (m == null) return '${value.toStringAsFixed(2)} $currencyCode';
  final num = m.group(0)!.trimRight();
  final dec = RegExp(r'[.,](\d{1,2})$').firstMatch(num);
  final digits = dec?.group(1)?.length ?? 0;
  var s = value.toStringAsFixed(digits);
  if (dec != null && num[dec.start] == ',') s = s.replaceAll('.', ',');
  return priceString.replaceRange(m.start, m.start + num.length, s);
}

/// Faturalama dönemi ekleri (App Store 3.1.2: dönem fiyatın yanında açıkça yazılır).
String perPackage(PackageType type) => switch (type) {
      PackageType.annual => t(' / yıl', ' / year'),
      PackageType.monthly => t(' / ay', ' / month'),
      PackageType.weekly => t(' / hafta', ' / week'),
      _ => '',
    };

String perUnit(PeriodUnit u) => switch (u) {
      PeriodUnit.year => t(' / yıl', ' / year'),
      PeriodUnit.month => t(' / ay', ' / month'),
      PeriodUnit.week => t(' / hafta', ' / week'),
      PeriodUnit.day => t(' / gün', ' / day'),
      PeriodUnit.unknown => '',
    };

/// "3 ay", "1 hafta", "7 gün" gibi süre.
String periodText(PeriodUnit u, int n) => switch (u) {
      PeriodUnit.year => enForm(t('{0} yıl', '{0} years', [n]), n, one: '1 year'),
      PeriodUnit.month => enForm(t('{0} ay', '{0} months', [n]), n, one: '1 month'),
      PeriodUnit.week => enForm(t('{0} hafta', '{0} weeks', [n]), n, one: '1 week'),
      _ => enForm(t('{0} gün', '{0} days', [n]), n, one: '1 day'),
    };

/// Tanıtım teklifinin koşulu: ne kadar süre, hangi fiyat, sonra hangi fiyattan yenilenir.
/// Apple yenileme fiyatının da açıkça yazılmasını ister (3.1.2).
String introTerms(IntroductoryPrice intro, StoreProduct p, PackageType type) {
  final total = periodText(intro.periodUnit, intro.periodNumberOfUnits * (intro.cycles < 1 ? 1 : intro.cycles));
  final then = '${p.priceString}${perPackage(type)}';
  if (intro.price <= 0) return t('İlk {0} ücretsiz, sonra {1}', '{0} free, then {1}', [total, then]);
  final first = intro.cycles > 1 ? '${intro.priceString}${perUnit(intro.periodUnit)}' : intro.priceString;
  return t('İlk {0} {1}, sonra {2}', 'First {0} for {1}, then {2}', [total, first, then]);
}

/// Küçük altın "PRO" etiketi.
class ProTag extends StatelessWidget {
  const ProTag({super.key, this.small = false, this.founder = false});
  final bool small;

  /// Kurucu üye: "PRO" yerine pembe-altın "KURUCU" etiketi.
  final bool founder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 7 : 9, vertical: small ? 2 : 3),
      decoration: BoxDecoration(
        color: _gold,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [BoxShadow(color: _goldDark, offset: Offset(0, 2))],
      ),
      child: Text('PRO', style: ts(small ? 10.5 : 12, 900, _goldInk, 1, .6)),
    );
  }
}

// ───────────────────────────── Paywall ─────────────────────────────

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  /// Mağaza inceleme görüntüsünde geliştirici düğmesi görünmesin (yalnızca testler).
  @visibleForTesting
  static bool hideDebug = false;
  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  PackageType? _plan;

  /// Paywall'daki Pro avantajları. Yeni bir Pro özelliği eklenince buraya da eklenmeli.
  /// Kısa tutmak için birbirine yakın özellikler tek satırda toplanır.
  List<(IconData, String, String)> get _features => [
        (Icons.lock_open_rounded, t('Tüm bölümler ve Atlas', 'All units and the Atlas'), t('Nodal, ventriküler, kalp durması, bloklar, büyük final ve atlastaki tüm ritimler', 'Nodal, ventricular, cardiac arrest, blocks, the grand finale and every rhythm in the Atlas')),
        (Icons.medical_services_rounded, t('Sahada ne yapılır?', 'What to do in the field'), t('Ritimlere göre ilaç, şok ve kalp uyarımı notları. Vaka soruları da dahil.', 'Drug, shock and pacing approach for every rhythm, plus case questions')),
        if (kCaseLangs.contains(Lang.i.code))
          (Icons.monitor_heart_rounded, t('Vaka Alıştırmaları', 'Case Drills'), t('Kalp durması, taşikardi ve blok vakalarında monitörü izle ve bir sonraki adıma karar ver.', 'The monitor changes and you make the call: cardiac arrest, tachycardia and block cases.')),
        (Icons.all_inclusive_rounded, t('Reklamsız, sınırsız kalp', 'No ads, unlimited hearts'), t('Reklam yok, hata yapınca ders bitmez', 'No ads, and mistakes never end a lesson')),
        (Icons.bolt_rounded, t('Tüm alıştırmalar', 'Every practice mode'), t('Kalp durması, hızlı ve yavaş ritim turları, 60 saniye turu ve Günün Ritmi', 'Cardiac arrest, fast and slow rhythm rounds, the 60-second round and Rhythm of the Day')),
        (Icons.insights_rounded, t('Kişisel tekrar', 'Personal review'), t('Hata defteri, tekrar zamanı gelen ritimleri hatırlatır. En çok hangi ritimlerde zorlandığını da görebilirsin.', 'Mistake Review brings rhythms back when they are due; weak spot analysis shows where you slip')),
        (Icons.assignment_turned_in_rounded, t('Sınav Modu ve Cep Kartı', 'Exam Mode and Pocket Card'), t('20 soruluk süreli sınav ve öğrendiğin ritimlerin özeti tek ekranda', 'A timed 20-question exam and a one-screen summary of the rhythms you learned')),
        (Icons.military_tech_rounded, t('Rozetler ve PRO etiketi', 'Badges and the PRO tag'), t('Tüm rozetler, sıralamada sarı PRO etiketi ve ad değiştirme', 'Every badge, a yellow PRO tag on the leaderboard and name changes')),
      ];

  PackageType? _offerType(Store s, List<PackageType> plans, PackageType? selected) {
    if (selected != null && s.introFor(s.package(selected)!) != null) return selected;
    for (final pt in plans) {
      if (s.introFor(s.package(pt)!) != null) return pt;
    }
    return null;
  }

  String _buttonText(Store s, Package? pkg, PackageType? type) {
    final go = t('PRO’YA GEÇ', 'GO PRO');
    if (pkg == null || type == null) return go;
    final intro = s.introFor(pkg);
    if (intro == null) return '$go · ${pkg.storeProduct.priceString}${perPackage(type)}';
    if (intro.price <= 0) return t('ÜCRETSİZ DENE', 'START FREE TRIAL');
    return '$go · ${intro.priceString}${intro.cycles > 1 ? perUnit(intro.periodUnit) : ''}';
  }

  Widget _introBanner(Store s, PackageType ot) {
    final pkg = s.package(ot)!;
    final intro = s.introFor(pkg)!;
    final free = intro.price <= 0;
    final pct = free ? null : introDiscountPercent(intro, pkg.storeProduct, ot);
    return _OfferBanner(
      badge: free ? t('ÜCRETSİZ DENEME', 'FREE TRIAL') : pct != null ? t('%{0} İNDİRİM', '{0}% OFF', [pct]) : null,
      price: free ? t('Ücretsiz', 'Free') : '${intro.priceString}${intro.cycles > 1 ? perUnit(intro.periodUnit) : ''}',
      oldPrice: '${pkg.storeProduct.priceString}${perPackage(ot)}',
      terms: introTerms(intro, pkg.storeProduct, ot),
      onTap: () {
        setState(() => _plan = ot);
        if (!s.busy) s.buy(pkg);
      },
    );
  }

  Widget _promoBanner(Store s, Package promo) {
    final p = promo.storeProduct, regular = s.package(PackageType.annual)!.storeProduct;
    final pct = ((1 - p.price / regular.price) * 100).round();
    return _OfferBanner(
      badge: pct >= 5 ? t('%{0} İNDİRİM', '{0}% OFF', [pct]) : null,
      price: '${p.priceString}${perPackage(PackageType.annual)}',
      oldPrice: '${regular.priceString}${perPackage(PackageType.annual)}',
      terms: t('Yıllık plan, her yıl {0} olarak yenilenir', 'Yearly plan, renews at {0} every year', [p.priceString]),
      onTap: () {
        if (!s.busy) s.buy(promo);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3A1230), Color(0xFF0E0F24)]),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: Listenable.merge([Store.i, Progress.i]),
            builder: (context, _) => Progress.i.pro ? _thanks(context) : _offer(context),
          ),
        ),
      ),
    );
  }

  Widget _thanks(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Space.xl),
      child: Column(children: [
        Expanded(
          child: LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Pulsi(size: 172, mood: PulsiMood.cheer, animate: !MediaQuery.disableAnimationsOf(context)),
                const SizedBox(height: Space.lg),
                Text(t('Pro aktif!', 'Pro is active!'), style: Txt.h1.copyWith(color: Colors.white), textAlign: TextAlign.center),
                const SizedBox(height: Space.sm),
                Text(t('Artık tüm bölümlere, saha notlarına, alıştırmalara, rozetlere ve analizlere erişebilirsin. Uygulamayı reklamsız kullanabilirsin.', 'All units, field notes, practice rounds, badges and analytics are unlocked and ads are gone. Happy studying.'), style: Txt.body.copyWith(color: Colors.white70), textAlign: TextAlign.center),
                const SizedBox(height: Space.lg),
              ]),
            ),
          )),
        ),
        PuffButton(color: _gold, shadow: _goldDark, onTap: () => Navigator.of(context).pop(), child: Text(t('DEVAM', 'CONTINUE'), style: Txt.btn.copyWith(color: _goldInk))),
      ]),
    );
  }

  Widget _offer(BuildContext context) {
    final s = Store.i;
    final plans = <PackageType>[
      for (final pt in [PackageType.annual, PackageType.monthly, PackageType.weekly, PackageType.lifetime])
        if (s.package(pt) != null) pt
    ];
    final selected = (_plan != null && plans.contains(_plan)) ? _plan : (plans.isNotEmpty ? plans.first : null);
    final pkg = selected == null ? null : s.package(selected);
    return Column(children: [
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: IconButton(icon: const Icon(Icons.close_rounded, color: Color(0x99FFFFFF), size: 28), onPressed: () => Navigator.of(context).pop()),
      ),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md), children: [
          Center(child: Pulsi(size: 64, mood: PulsiMood.cheer, animate: !MediaQuery.disableAnimationsOf(context))),
          const SizedBox(height: 6),
          Center(child: Text('${Cfg.appName} Pro', style: Txt.h1.copyWith(color: Colors.white), textAlign: TextAlign.center)),
          const SizedBox(height: 4),
          Center(child: Text(t('Derslere, saha notlarına ve alıştırmalara tam erişim', 'For those who truly want to master the ECG'), style: ts(15, 700, const Color(0xB3FFFFFF)), textAlign: TextAlign.center)),
          const SizedBox(height: 12),
          // Avantajların kısa özeti ilk bakışta görünsün; ayrıntılı liste planların altında.
          _FeatureGlance(items: [for (final f in _features.take(6)) f.$2]),
          const SizedBox(height: 14),
          if (plans.isEmpty && s.loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: _gold))),
            )
          else if (plans.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(children: [
                Text(
                  t('Satın alma seçenekleri şu an yüklenemedi. İnternet bağlantını kontrol edip tekrar dene.', 'Purchase options could not be loaded right now. Check your connection and try again.'),
                  style: ts(14, 800, const Color(0xFFFF9DB0), 1.35),
                  textAlign: TextAlign.center,
                ),
                TextButton(onPressed: s.refresh, child: Text(t('Tekrar dene', 'Try again'), style: ts(14, 900, _gold))),
              ]),
            ),
          // Sınırlı süreli indirim: planların üstünde ayrı, göze çarpan bir alan. Seçili planda indirim yoksa
          // indirimli ilk plan gösterilir; dokununca o plan seçilir ve satın alma hemen başlar.
          // Ayrı indirimli yıllık teklif varsa o gösterilir; dokununca doğrudan o ürün satın alınır.
          if (s.promo case final promo?) ...[
            _promoBanner(s, promo),
            const SizedBox(height: 12),
          ] else if (_offerType(s, plans, selected) case final ot?) ...[
            _introBanner(s, ot),
            const SizedBox(height: 12),
          ],
          for (final pt in plans) ...[
            _PlanCard(type: pt, pkg: s.package(pt)!, intro: s.introFor(s.package(pt)!), monthly: s.package(PackageType.monthly), selected: selected == pt, onTap: () => setState(() => _plan = pt)),
            const SizedBox(height: 10),
          ],
          if (s.message != null) ...[
            const SizedBox(height: 4),
            Text(s.message!, style: ts(13.5, 800, const Color(0xFFFF9DB0), 1.35), textAlign: TextAlign.center),
          ],
          const SizedBox(height: 18),
          for (final f in _features)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: const Color(0x26FFC53D), borderRadius: BorderRadius.circular(13)),
                  child: Icon(f.$1, color: _gold, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(f.$2, style: ts(16.5, 900, Colors.white, 1.2)),
                    const SizedBox(height: 1),
                    Text(f.$3, style: ts(13.5, 700, const Color(0xB3FFFFFF), 1.3)),
                  ]),
                ),
              ]),
            ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 6, 22, 6),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          PuffButton(
            color: _gold,
            shadow: _goldDark,
            onTap: (pkg == null || s.busy) ? null : () => s.buy(pkg),
            child: s.busy
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 3, color: _goldInk))
                : FittedBox(fit: BoxFit.scaleDown, child: Text(_buttonText(s, pkg, selected), style: Txt.btn.copyWith(color: _goldInk), maxLines: 1)),
          ),
          const SizedBox(height: 2),
          TextButton(onPressed: s.busy ? null : s.restore, child: Text(t('Satın alımları geri yükle', 'Restore purchases'), style: ts(14, 800, const Color(0xCCFFFFFF)))),
          if (kDebugMode && !PaywallScreen.hideDebug)
            TextButton(
              onPressed: () => Progress.i.setPro(true),
              child: Text(t('Geliştirici: Pro’yu aç (yalnızca debug)', 'Developer: unlock Pro (debug only)'), style: ts(12, 800, const Color(0x80FFFFFF))),
            ),
          Wrap(alignment: WrapAlignment.center, children: [
            TextButton(onPressed: () => openLink(Cfg.termsUrl), child: Text(t('Kullanım Koşulları', 'Terms of Use'), style: ts(12, 800, const Color(0x99FFFFFF)))),
            if (Cfg.privacyUrl.isNotEmpty) TextButton(onPressed: () => openLink(Cfg.privacyUrl), child: Text(t('Gizlilik Politikası', 'Privacy Policy'), style: ts(12, 800, const Color(0x99FFFFFF)))),
          ]),
          Text(
            t('Abonelikler, dönem bitiminden en az 24 saat önce iptal edilmediği sürece otomatik yenilenir. Yönetmek ve iptal etmek için mağaza hesap ayarlarını kullan.',
                'Subscriptions renew automatically unless canceled at least 24 hours before the end of the period. Manage or cancel them in your store account settings.'),
            style: ts(11, 600, const Color(0x80FFFFFF), 1.35),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
        ]),
      ),
    ]);
  }
}

double _months(PeriodUnit u) => switch (u) {
      PeriodUnit.year => 12,
      PeriodUnit.month => 1,
      PeriodUnit.week => 7 / 30,
      PeriodUnit.day => 1 / 30,
      PeriodUnit.unknown => 0,
    };

double _packageMonths(PackageType t0) => switch (t0) {
      PackageType.annual => 12,
      PackageType.monthly => 1,
      PackageType.weekly => 7 / 30,
      _ => 0,
    };

/// İndirimli dönemde aylık ödenenin normal aylık fiyata göre indirim yüzdesi; hesaplanamazsa null.
int? introDiscountPercent(IntroductoryPrice intro, StoreProduct p, PackageType type) {
  final regularMonths = _packageMonths(type), introMonths = _months(intro.periodUnit) * intro.periodNumberOfUnits;
  if (regularMonths <= 0 || introMonths <= 0 || p.price <= 0) return null;
  final pct = ((1 - (intro.price / introMonths) / (p.price / regularMonths)) * 100).round();
  return pct >= 5 && pct <= 100 ? pct : null;
}

/// Pro avantajlarının iki sütunlu kısa özeti (yalnızca başlıklar).
class _FeatureGlance extends StatelessWidget {
  const _FeatureGlance({required this.items});
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    Widget cell(String s) => Expanded(
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.check_circle_rounded, color: _gold, size: 17)),
            const SizedBox(width: 6),
            Expanded(child: Text(s, style: ts(13, 800, Colors.white, 1.25))),
          ]),
        );
    return Column(children: [
      for (var i = 0; i < items.length; i += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            cell(items[i]),
            const SizedBox(width: 10),
            if (i + 1 < items.length) cell(items[i + 1]) else const Spacer(),
          ]),
        ),
    ]);
  }
}

/// Paywall'ın en göze çarpan yeri: sınırlı süreli indirim ya da ücretsiz deneme.
class _OfferBanner extends StatelessWidget {
  const _OfferBanner({required this.price, required this.oldPrice, required this.terms, required this.onTap, this.badge});
  final String? badge;
  final String price, oldPrice, terms;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: () {
          Audio.tap();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFF4D6D), Color(0xFFFF8A3D)]),
            borderRadius: BorderRadius.circular(Corners.card),
            border: Border.all(color: _gold, width: 2.2),
            boxShadow: const [BoxShadow(color: Color(0x55FF4D6D), blurRadius: 18, offset: Offset(0, 6))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.timer_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 6),
              Expanded(child: Text(t('SINIRLI SÜRELİ İNDİRİM', 'LIMITED-TIME OFFER'), style: ts(15, 900, Colors.white, 1.15, .5))),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(color: _gold, borderRadius: BorderRadius.circular(10)),
                  child: Text(badge!, style: ts(13, 900, _goldInk, 1, .4)),
                ),
            ]),
            const SizedBox(height: 8),
            Wrap(crossAxisAlignment: WrapCrossAlignment.end, spacing: 8, runSpacing: 2, children: [
              Text(price, style: ts(26, 900, Colors.white, 1.1)),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(oldPrice,
                    style: ts(15, 800, const Color(0xCCFFFFFF)).copyWith(decoration: TextDecoration.lineThrough, decorationColor: Colors.white, decorationThickness: 2)),
              ),
            ]),
            const SizedBox(height: 4),
            Text(terms, style: ts(13.5, 800, Colors.white, 1.3)),
            const SizedBox(height: 2),
            Text(t('Bu fiyat yalnızca yeni abonelere ve kısa bir süre için geçerli.', 'This price is for new subscribers only and for a limited time.'), style: ts(12, 700, const Color(0xE6FFFFFF), 1.3)),
          ]),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.type, required this.pkg, required this.selected, required this.onTap, this.monthly, this.intro});
  final PackageType type;
  final Package pkg;

  /// Bu kullanıcıya uygulanacak indirimli ilk dönem ya da ücretsiz deneme.
  final IntroductoryPrice? intro;
  final Package? monthly;
  final bool selected;
  final VoidCallback onTap;

  String get _title => switch (type) {
        PackageType.annual => t('Yıllık', 'Yearly'),
        PackageType.monthly => t('Aylık', 'Monthly'),
        PackageType.weekly => t('Haftalık', 'Weekly'),
        _ => t('Ömür boyu', 'Lifetime'),
      };

  /// Yıllık paketin aylığa göre tasarrufu, iki fiyat da mağazadan geldiyse.
  /// İndirim varken gösterilmez: indirim yüzdesi yukarıdaki alanda yazar, iki ayrı yüzde karışıyordu.
  int? get _saving {
    final m = monthly?.storeProduct;
    if (type != PackageType.annual || m == null || m.price <= 0) return null;
    if (intro != null) return null;
    final pct = ((1 - pkg.storeProduct.price / (m.price * 12)) * 100).round();
    return pct >= 5 ? pct : null;
  }

  String get _sub {
    final p = pkg.storeProduct;
    if (intro != null) return introTerms(intro!, p, type);
    return switch (type) {
      // Aylık tutar mağazanın fiyat biçimiyle yazılır (₺41,67 gibi); {1} boş kalır, fazla boşluk temizlenir.
      PackageType.annual => t('Yılda bir yenilenir · ayda yaklaşık {0} {1}', 'Renews yearly · about {0} {1} a month', [priceLike(p.priceString, p.price / 12, p.currencyCode), ''])
          .replaceAll(RegExp(r' {2,}'), ' ')
          .trim(),
      PackageType.monthly => t('Her ay yenilenir', 'Renews every month'),
      PackageType.weekly => t('Her hafta yenilenir', 'Renews every week'),
      _ => t('Tek seferlik ödeme, abonelik yok', 'One-time payment, no subscription'),
    };
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Audio.tap();
        onTap();
      },
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : studyTransition,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0x26FFC53D) : const Color(0x14FFFFFF),
          borderRadius: BorderRadius.circular(Corners.card),
          border: Border.all(color: selected ? _gold : const Color(0x33FFFFFF), width: 2.2),
        ),
        child: Row(children: [
          Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: selected ? _gold : const Color(0x80FFFFFF), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(_title, style: ts(17, 900, Colors.white)),
                if (type == PackageType.annual)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: _gold, borderRadius: BorderRadius.circular(8)),
                    child: Text(_saving != null ? t('%{0} TASARRUF', 'SAVE {0}%', [_saving]) : t('EN AVANTAJLI', 'BEST VALUE'), style: ts(10.5, 900, _goldInk, 1, .4)),
                  ),
              ]),
              const SizedBox(height: 2),
              Text(_sub, style: ts(13, 700, const Color(0xB3FFFFFF))),
            ]),
          ),
          if (intro == null)
            Text(pkg.storeProduct.priceString, style: ts(17, 900, selected ? _gold : Colors.white))
          else
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              // Eski fiyat üstü çizili, indirimli ilk dönem fiyatı büyük.
              Text(pkg.storeProduct.priceString,
                  style: ts(13, 800, const Color(0x99FFFFFF)).copyWith(decoration: TextDecoration.lineThrough, decorationColor: const Color(0x99FFFFFF))),
              Text(intro!.price <= 0 ? t('Ücretsiz', 'Free') : intro!.priceString, style: ts(17, 900, selected ? _gold : Colors.white)),
            ]),
        ]),
      ),
    );
  }
}

// ───────────────────────────── Rozetler ─────────────────────────────

class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) {
        final p = Progress.i;
        final earned = earnedMedalIds();
        final hiddenEarned = kMedals.where((m) => !m.teaser && earned.contains(m.id)).length;
        final hints = proHintsVisible;
        // Ücretsiz bölümler bitene kadar yalnızca ücretsiz rozetler listelenir, Pro rozetleri hiç belli edilmez.
        final shownMedals = (p.pro || hints) ? listedMedals(earned) : kMedals.where((m) => m.teaser).toList();
        final visibleTotal = p.pro ? listedMedals(earned).length : kMedals.where((m) => m.teaser).length;
        final visibleEarned = kMedals.where((m) => (p.pro || m.teaser) && earned.contains(m.id)).length;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: C.bg,
            surfaceTintColor: C.bg,
            elevation: 0,
            leading: IconButton(icon: const Icon(Icons.arrow_back_rounded, size: 28, color: C.inkSoft), onPressed: () => Navigator.of(context).pop()),
            title: Text(t('Rozetler', 'Badges'), style: ts(21, 900, C.ink)),
          ),
          body: ListView(padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.xl), children: [
            Text(t('Kazandığın rozetler: {0}/{1}', '{0}/{1} earned', [visibleEarned, visibleTotal]), style: Txt.bodySoft),
            const SizedBox(height: 14),
            if (!p.pro && hints)
              GestureDetector(
                onTap: () => openPaywall(context),
                child: Panel(
                  color: const Color(0xFFFFF3D1),
                  border: const Color(0xFFFFDC85),
                  child: Row(children: [
                    const Icon(Icons.lock_rounded, color: _goldDark, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        hiddenEarned > 0
                            ? enForm(t('Pro’da {0} rozetin seni bekliyor. Açmak için dokun.', '{0} badges are waiting for you in Pro. Tap to unlock.', [hiddenEarned]), hiddenEarned,
                                one: '1 badge is waiting for you in Pro. Tap to unlock.')
                            : t('Tüm rozet koleksiyonu {0} Pro ile açılır.', 'The full badge collection unlocks with {0} Pro.', [Cfg.appName]),
                        style: ts(15, 800, const Color(0xFF6B4B00), 1.3),
                      ),
                    ),
                  ]),
                ),
              ),
            const SizedBox(height: 16),
            for (final medal in shownMedals)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: Panel(
                  raised: false,
                  radius: Corners.card,
                  padding: EdgeInsets.zero,
                  child: Material(
                    color: Colors.transparent,
                    child: ListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Corners.card)),
                      leading: MedalView(medal: medal, earned: earned.contains(medal.id), locked: !p.pro && !medal.teaser, size: 46),
                      title: Text(!p.pro && !medal.teaser ? t('Pro rozeti', 'Pro badge') : medal.title, style: Txt.body),
                      trailing: Icon(
                        !p.pro && !medal.teaser ? Icons.lock_rounded
                            : earned.contains(medal.id) ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
                        color: C.englishName,
                      ),
                      onTap: () => _open(context, medal, earned.contains(medal.id), !p.pro && !medal.teaser),
                    ),
                  ),
                ),
              ),
          ]),
        );
      },
    );
  }

  void _open(BuildContext context, Medal m, bool earned, bool proLocked) {
    if (proLocked) {
      openPaywall(context);
      return;
    }
    Audio.tap();
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            MedalView(medal: m, earned: earned, size: 110),
            const SizedBox(height: 14),
            Text(m.title, style: Txt.h2, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(m.desc, style: Txt.bodySoft, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Text(earned ? t('Kazandın', 'Earned') : t('Henüz kazanılmadı', 'Not earned yet'), style: ts(14, 900, earned ? C.mintDark : C.inkSoft)),
            const SizedBox(height: 16),
            PuffButton(color: m.color, shadow: m.dark, onTap: () => Navigator.of(ctx).pop(), child: Text(t('TAMAM', 'OK'))),
          ]),
        ),
      ),
    );
  }
}

// ───────────────────────────── Zayıf noktalar ─────────────────────────────

class WeakSpotsSection extends StatelessWidget {
  const WeakSpotsSection({super.key});

  // const örnek olduğu için üst widget yeniden çizilince güncellenmez; Pro açılınca hemen değişsin diye kendi dinler.
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: Progress.i, builder: (context, _) => _build(context));

  Widget _build(BuildContext context) {
    final p = Progress.i;
    if (!p.pro) {
      return GestureDetector(
        onTap: () => openPaywall(context),
        child: Panel(
          raised: false,
          radius: Corners.card,
          child: Row(children: [
            const Icon(Icons.insights_rounded, color: C.heart, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('Zayıf noktaların', 'Your weak spots'), style: Txt.h3),
                const SizedBox(height: 2),
                Text(t('En çok zorlandığın ritimleri gör ve bu ritimleri tekrar et.', 'See which rhythms you miss and play a custom round on them.'), style: Txt.small),
              ]),
            ),
          ]),
        ),
      );
    }
    final weak = p.weakSpots().take(5).toList();
    return Panel(
      raised: false,
      radius: Corners.card,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.insights_rounded, color: C.heart, size: 26),
          const SizedBox(width: 8),
          Expanded(child: Text(t('Zayıf noktaların', 'Your weak spots'), style: Txt.h3)),
        ]),
        const SizedBox(height: 12),
        if (weak.isEmpty)
          Text(t('Birkaç ders bitir. En çok zorlandığın ritimler burada görünecek.', 'Not enough data yet. As you finish a few lessons, the rhythms you struggle with most will show up here.'), style: Txt.bodySoft)
        else ...[
          for (final e in weak)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                Expanded(flex: 5, child: RhythmNameText(rhythmById(e.key)?.name ?? kEnglishNames[e.key] ?? e.key, rhythmId: e.key, style: ts(14, 800, C.ink, 1.2))),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(value: e.value, minHeight: 9, backgroundColor: C.line, valueColor: const AlwaysStoppedAnimation(C.heart)),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(width: 40, child: Text(t('%{0}', '{0}%', [(e.value * 100).round()]), style: ts(13, 900, C.heartDark), textAlign: TextAlign.right)),
              ]),
            ),
          const SizedBox(height: 6),
          PuffButton(
            onTap: () {
              final lesson = Lesson(
                id: 'p_weak',
                title: 'Zayıf Noktalar Turu',
                titleEn: 'Weak Spots Round',
                kind: LessonKind.practice,
                icon: Icons.insights_rounded,
                rhythmIds: weak.map((e) => e.key).toList(),
                count: 10,
              );
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LessonScreen(lesson: lesson)));
            },
            child: Text(t('ZAYIF NOKTALAR TURU', 'WEAK SPOTS ROUND')),
          ),
        ],
      ]),
    );
  }
}
