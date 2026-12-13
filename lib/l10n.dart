import 'dart:convert';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n_key.dart';
import 'l10n_ready.dart';
import 'rework_source_aliases.dart';

export 'l10n_key.dart' show keyOf;

/// Uygulama dili. [code] App Store / iOS yerelleştirme kodudur (örn. pt-BR, zh-Hans).
class AppLang {
  const AppLang(this.code, this.native, {this.rtl = false});
  final String code, native;
  final bool rtl;

  /// Flutter Locale karşılığı.
  Locale get locale {
    final p = code.split('-');
    if (p.length == 1) return Locale(p[0]);
    if (p[1].length == 4) return Locale.fromSubtags(languageCode: p[0], scriptCode: p[1]);
    return Locale(p[0], p[1]);
  }
}

/// Rhythmo’nun hedeflenen uygulama dilleri.
/// Türkçe ve İngilizce kaynak dillerdir; diğerleri assets/i18n/<kod>.json dosyasından yüklenir.
/// Kullanıcıya yalnızca incelemeden geçip yayınlananlar ([kLangs]) gösterilir.
const kAllLangs = <AppLang>[
  AppLang('en', 'English'),
  AppLang('tr', 'Türkçe'),
  AppLang('ar', 'العربية', rtl: true),
  AppLang('bn', 'বাংলা'),
  AppLang('ca', 'Català'),
  AppLang('cs', 'Čeština'),
  AppLang('da', 'Dansk'),
  AppLang('de', 'Deutsch'),
  AppLang('el', 'Ελληνικά'),
  AppLang('es', 'Español'),
  AppLang('fi', 'Suomi'),
  AppLang('fr', 'Français'),
  AppLang('he', 'עברית', rtl: true),
  AppLang('hi', 'हिन्दी'),
  AppLang('hr', 'Hrvatski'),
  AppLang('hu', 'Magyar'),
  AppLang('id', 'Bahasa Indonesia'),
  AppLang('it', 'Italiano'),
  AppLang('ja', '日本語'),
  AppLang('ko', '한국어'),
  AppLang('ms', 'Bahasa Melayu'),
  AppLang('nb', 'Norsk bokmål'),
  AppLang('nl', 'Nederlands'),
  AppLang('pl', 'Polski'),
  AppLang('pt-BR', 'Português (Brasil)'),
  AppLang('pt-PT', 'Português (Portugal)'),
  AppLang('ro', 'Română'),
  AppLang('ru', 'Русский'),
  AppLang('sk', 'Slovenčina'),
  AppLang('sl', 'Slovenščina'),
  AppLang('sv', 'Svenska'),
  AppLang('th', 'ไทย'),
  AppLang('uk', 'Українська'),
  AppLang('ur', 'اردو', rtl: true),
  AppLang('vi', 'Tiếng Việt'),
  AppLang('zh-Hans', '简体中文'),
  AppLang('zh-Hant', '繁體中文'),
];

/// Dil seçicide, cihaz dili eşleşmesinde ve iOS/Android listelerinde yer alan diller (lib/l10n_ready.dart, i18n_apply üretir).
final _published = [for (final l in kAllLangs) if (kReadyLangCodes.contains(l.code)) l];
Map<String, Map<String, Object?>> _review = const {};

/// Only the generated review entry point supplies draft translations.
/// Release builds and automatic locale detection always use published locales.
void installLocaleReview(Map<String, Map<String, Object?>> drafts) {
  if (kReleaseMode || drafts.keys.any(kReadyLangCodes.contains)) {
    throw StateError('Invalid locale review configuration');
  }
  _review = Map.unmodifiable(drafts);
}

bool reviewingLocale(String code) => _review.containsKey(code);

List<AppLang> get kLangs => _review.isEmpty ? _published : [
  ..._published,
  for (final l in kAllLangs) if (reviewingLocale(l.code)) l,
];

AppLang langOf(String code) => kAllLangs.firstWhere((l) => l.code == code, orElse: () => kAllLangs.first);

/// Cihaz yerel ayarını yayınlanmış bir dile eşler; yoksa null (uygulama İngilizce açılır).
String? matchLocale(Locale l, {List<AppLang>? among}) {
  final r = _rawMatch(l, among ?? _published);
  return r != null && (among ?? _published).any((x) => x.code == r) ? r : null;
}

String? _rawMatch(Locale l, List<AppLang> list) {
  final lc = l.languageCode.toLowerCase();
  final cc = (l.countryCode ?? '').toUpperCase();
  final sc = l.scriptCode ?? '';
  switch (lc) {
    case 'zh':
      if (sc == 'Hant' || const {'TW', 'HK', 'MO'}.contains(cc)) return 'zh-Hant';
      return 'zh-Hans';
    case 'pt':
      if (cc.isEmpty || cc == 'BR') return 'pt-BR';
      return 'pt-PT';
    case 'no':
    case 'nn':
    case 'nb':
      return 'nb';
    case 'iw':
      return 'he';
    case 'in':
      return 'id';
  }
  for (final x in list) {
    if (x.code == lc) return x.code;
  }
  return null;
}

/// CLDR çoğul kategorisi (tam sayılar için).
String pluralCategory(String code, int n) {
  final lang = code.split('-').first;
  final m10 = n % 10, m100 = n % 100;
  switch (lang) {
    case 'ja':
    case 'ko':
    case 'zh':
    case 'th':
    case 'ms':
    case 'vi':
    case 'id':
      return 'other';
    case 'fr':
    case 'hi':
    case 'bn':
      return n == 0 || n == 1 ? 'one' : 'other';
    case 'pt':
      if (code == 'pt-PT') return n == 1 ? 'one' : 'other';
      return n == 0 || n == 1 ? 'one' : 'other';
    case 'ru':
    case 'uk':
      if (m10 == 1 && m100 != 11) return 'one';
      if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'few';
      return 'many';
    case 'hr':
      if (m10 == 1 && m100 != 11) return 'one';
      if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'few';
      return 'other';
    case 'sl':
      if (m100 == 1) return 'one';
      if (m100 == 2) return 'two';
      if (m100 == 3 || m100 == 4) return 'few';
      return 'other';
    case 'pl':
      if (n == 1) return 'one';
      if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'few';
      return 'many';
    case 'cs':
    case 'sk':
      if (n == 1) return 'one';
      if (n >= 2 && n <= 4) return 'few';
      return 'other';
    case 'ro':
      if (n == 1) return 'one';
      if (n == 0 || (m100 >= 1 && m100 <= 19)) return 'few';
      return 'other';
    case 'ar':
      if (n == 0) return 'zero';
      if (n == 1) return 'one';
      if (n == 2) return 'two';
      if (m100 >= 3 && m100 <= 10) return 'few';
      if (m100 >= 11 && m100 <= 99) return 'many';
      return 'other';
    case 'he':
      if (n == 1) return 'one';
      if (n == 2) return 'two';
      return 'other';
    default: // en, de, nl, sv, da, nb, fi, it, es, el, hu, tr, ca
      return n == 1 ? 'one' : 'other';
  }
}

/// Dil yönetimi: kayıtlı seçim > cihaz dili > İngilizce.
class Lang extends ChangeNotifier {
  Lang._();
  static final Lang i = Lang._();

  String code = 'en';

  /// Eski API: Türkçe dışındaki her dil.
  bool get en => code != 'tr';
  bool get rtl => langOf(code).rtl;
  AppLang get current => langOf(code);

  Map<String, Object?> _strings = const {};

  /// Testler ve katalog aracı için: çeviri tablosunu doğrudan verir.
  @visibleForTesting
  void debugUse(String c, Map<String, Object?> strings) {
    code = c;
    _strings = strings;
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final saved = p.getString('lang');
    String? c;
    if (saved != null && kLangs.any((l) => l.code == saved)) {
      c = saved;
    } else {
      for (final l in PlatformDispatcher.instance.locales) {
        c = matchLocale(l);
        if (c != null) break;
      }
    }
    await _apply(c ?? 'en');
  }

  Future<void> _apply(String c) async {
    var s = const <String, Object?>{};
    if (reviewingLocale(c)) {
      s = _review[c]!;
    } else if (c != 'tr' && c != 'en') {
      try {
        s = (jsonDecode(await rootBundle.loadString('assets/i18n/$c.json')) as Map).cast<String, Object?>();
      } catch (_) {
        // Dosya yoksa İngilizceye düş: uygulama asla boş metin göstermez.
      }
    }
    _strings = s;
    code = c;
  }

  Future<void> set(String c) async {
    await _apply(c);
    if (!reviewingLocale(c)) {
      final p = await SharedPreferences.getInstance();
      await p.setString('lang', c);
    }
    notifyListeners();
  }

  /// İngilizce kaynağın bu dildeki karşılığı (çoğul biçim seçilir). Yoksa null.
  String? lookup(String en, List<Object?> args) {
    final key = keyOf(en);
    final v = _strings[key] ?? _strings[kReworkSourceAliases[key]];
    if (v is String) return v.isEmpty ? null : v;
    if (v is Map) {
      final idx = v['_n'] is int ? v['_n'] as int : args.indexWhere((a) => a is int);
      final n = idx >= 0 && idx < args.length && args[idx] is int ? args[idx] as int : 0;
      final s = v[pluralCategory(code, n)] ?? v['other'];
      return s is String && s.isNotEmpty ? s : null;
    }
    return null;
  }
}

String _fill(String s, List<Object?> args) {
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  return s;
}

/// Satır içi çeviri: t('Türkçe', 'English', [yer tutucular]). Diğer diller İngilizce kaynaktan çevrilir.
String t(String tr, String en, [List<Object?> args = const []]) {
  final l = Lang.i;
  final s = switch (l.code) { 'tr' => tr, 'en' => en, _ => l.lookup(en, args) ?? en };
  return _fill(s, args);
}

/// İngilizce tekil/çoğul düzeltmesi: diğer diller kendi çoğul tablosunu kullanır, Türkçede gerek yok.
/// İngilizcede [n] 1 ise [one], değilse [other] (verildiyse) gösterilir. Anahtar [s]'yi üreten t() çağrısında kalır.
String enForm(String s, int n, {String? one, String? other}) {
  if (Lang.i.code != 'en') return s;
  if (n == 1 && one != null) return one;
  if (n != 1 && other != null) return other;
  return s;
}

/// Yalnızca İngilizce kaynağı olan içerik (ritim verisi): çeviri yoksa İngilizce.
String tx(String en, [List<Object?> args = const []]) {
  final l = Lang.i;
  final s = l.code == 'en' || l.code == 'tr' ? en : (l.lookup(en, args) ?? en);
  return _fill(s, args);
}
