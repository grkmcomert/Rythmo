// Çevirileri uygulamaya ve mağazaya uygular (tekrar çalıştırılabilir, sonuç hep aynı):
//   dart tool/i18n_apply.dart
// 1) i18n/work/<kod>/{ui,course,rhythms}.json  -> assets/i18n/<kod>.json
// 2) i18n/work/<kod>/store/<yerel>.json        -> i18n/store/<yerel>.json ve fastlane/metadata/<yerel>/*.txt
// 3) iOS: <kod>.lproj/InfoPlist.strings, Xcode proje kaydı, knownRegions, CFBundleLocalizations
// 4) Android: res/xml/locales_config.xml + manifest android:localeConfig
import 'dart:convert';
import 'dart:io';

/// lib/l10n.dart > kAllLangs ile aynı sıra ve kodlar.
const allLangs = [
  'en', 'tr', 'ar', 'bn', 'ca', 'cs', 'da', 'de', 'el', 'es', 'fi', 'fr', 'he', 'hi', 'hu', 'id', 'it', 'ja', //
  'ko', 'nb', 'nl', 'pl', 'pt-BR', 'pt-PT', 'ro', 'ru', 'sk', 'sv', 'th', 'uk', 'vi', 'zh-Hans', 'zh-Hant',
];

const attEn = 'Used to show you more relevant ads in the free version; the app works the same if you decline.';

String keyOf(String en) {
  var h = 0x811c9dc5;
  for (final c in en.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(16).padLeft(8, '0');
}

/// Xcode nesne kimliği: isimden türetilmiş, sabit 24 hex.
String xid(String name) {
  var a = 0x811c9dc5, b = 0x01000193, c = 0x9e3779b9;
  for (final u in name.codeUnits) {
    a = ((a ^ u) * 0x01000193) & 0xffffffff;
    b = ((b ^ u) * 0x5bd1e995) & 0xffffffff;
    c = ((c ^ u) * 0x27d4eb2d) & 0xffffffff;
  }
  String h(int x) => x.toRadixString(16).padLeft(8, '0').toUpperCase();
  return 'A1${h(a).substring(2)}${h(b)}${h(c)}';
}

String esc(String s) => s.replaceAll('\\', '\\\\').replaceAll('"', '\\"').replaceAll('\n', '\\n');

void main(List<String> args) {
  final root = File.fromUri(Platform.script).parent.parent.path;
  // Yalnızca "REVIEWED" işaretli (bağımsız incelemeden geçmiş) diller yayınlanır. --draft: taslakları da uygular (yalnızca yerel deneme için).
  final draft = args.contains("--draft");
  bool complete(String c) => ["ui", "course", "rhythms"].every((p) => File("$root/i18n/work/$c/$p.json").existsSync());
  final langs = <String>["en", "tr", for (final c in allLangs.skip(2)) if (complete(c) && (draft || File("$root/i18n/work/$c/REVIEWED").existsSync())) c];
  final held = [for (final c in allLangs.skip(2)) if (!langs.contains(c)) c];

  // Yayınlanmayan dillerin kalıntılarını temizle: uygulamada, iOS'ta, mağaza dosyalarında görünmesinler.
  for (final c in held) {
    final a = File('$root/assets/i18n/$c.json');
    if (a.existsSync()) a.deleteSync();
    final l = Directory('$root/ios/Runner/$c.lproj');
    if (l.existsSync()) l.deleteSync(recursive: true);
    final sd = Directory('$root/i18n/work/$c/store');
    if (sd.existsSync()) {
      for (final f in sd.listSync().whereType<File>()) {
        final loc = f.uri.pathSegments.last.replaceAll('.json', '');
        final s = File('$root/i18n/store/$loc.json');
        if (s.existsSync()) s.deleteSync();
        final fl = Directory('$root/fastlane/metadata/$loc');
        if (fl.existsSync()) fl.deleteSync(recursive: true);
      }
    }
  }
  // Dil seçici, cihaz dili eşleşmesi, iOS ve Android listeleri yalnızca bu kodlarla çalışır.
  File('$root/lib/l10n_ready.dart').writeAsStringSync(
    '// tool/i18n_apply.dart tarafından üretilir. Elle düzenleme.\n'
    '// Yayınlanan (bağımsız incelemeden geçmiş) uygulama dilleri.\n'
    'const kReadyLangCodes = <String>[${langs.map((l) => "'$l'").join(', ')}];\n',
  );
  stdout.writeln('yayınlanan diller (${langs.length}): ${langs.join(', ')}');
  stdout.writeln('bekletilen diller (${held.length}): ${held.join(', ')}');
  final enc = const JsonEncoder.withIndent('  ');
  final catalog = (jsonDecode(File('$root/i18n/catalog.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();
  final attTr = catalog.firstWhere((e) => e['en'] == attEn)['tr'] as String;

  // 1) Uygulama metinleri.
  final att = <String, String>{'en': attEn, 'tr': attTr};
  final merged = <String>[];
  for (final code in langs.skip(2)) {
    final dir = Directory('$root/i18n/work/$code');
    if (!dir.existsSync()) continue;
    final out = <String, Object?>{};
    for (final part in ['ui', 'course', 'rhythms']) {
      final f = File('${dir.path}/$part.json');
      if (f.existsSync()) out.addAll(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>);
    }
    if (out.isEmpty) continue;
    final sorted = Map.fromEntries(out.entries.toList()..sort((x, y) => x.key.compareTo(y.key)));
    File('$root/assets/i18n/$code.json').writeAsStringSync(jsonEncode(sorted));
    merged.add(code);
  }
  for (final code in langs.skip(2)) {
    final f = File('$root/assets/i18n/$code.json');
    if (!f.existsSync()) continue;
    final m = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    final v = m[keyOf(attEn)];
    if (v is String && v.isNotEmpty) att[code] = v;
  }
  stdout.writeln('uygulama dilleri birleştirildi: ${merged.join(', ')}');

  // 2) Mağaza metinleri.
  for (final code in langs.skip(2)) {
    final dir = Directory('$root/i18n/work/$code/store');
    if (!dir.existsSync()) continue;
    for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      // App Store Connect İsveççe için yalnızca "sv" kodunu kabul eder
      if (f.uri.pathSegments.last == 'sv-SE.json') continue;
      f.copySync('$root/i18n/store/${f.uri.pathSegments.last}');
    }
  }
  final stores = Directory('$root/i18n/store').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final f in stores) {
    final loc = f.uri.pathSegments.last.replaceAll('.json', '');
    final m = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    final d = Directory('$root/fastlane/metadata/$loc')..createSync(recursive: true);
    for (final field in ['name', 'subtitle', 'keywords', 'promotional_text', 'description', 'release_notes']) {
      var text = (m[field] as String).trim();
      if (field == 'description') {
        // Apple standart EULA bağlantısı her dilde aynı etiketle: "EULA: <url>"
        text = text
            .split('\n')
            .map((l) => l.contains('stdeula') ? 'EULA: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/' : l)
            .join('\n');
      }
      File('${d.path}/$field.txt').writeAsStringSync('$text\n');
    }
    File('${d.path}/privacy_url.txt').writeAsStringSync('https://grkmcomert.github.io/rythmo/privacy.html\n');
    File('${d.path}/support_url.txt').writeAsStringSync('https://grkmcomert.github.io/\n');
    File('${d.path}/marketing_url.txt').writeAsStringSync('https://grkmcomert.github.io/\n');
  }
  stdout.writeln('mağaza yerelleştirmeleri: ${stores.length}');

  // 3) iOS.
  final ios = '$root/ios/Runner';
  for (final code in langs) {
    final d = Directory('$ios/$code.lproj')..createSync(recursive: true);
    File('${d.path}/InfoPlist.strings').writeAsStringSync(
      '/* Rythmo: tool/i18n_apply.dart tarafından üretilir. Elle düzenleme. */\n'
      '"CFBundleDisplayName" = "Rythmo";\n'
      '"NSUserTrackingUsageDescription" = "${esc(att[code] ?? attEn)}";\n',
    );
  }
  final plistF = File('$ios/Info.plist');
  var plist = plistF.readAsStringSync();
  plist = plist.replaceFirst(
    RegExp(r'<key>CFBundleLocalizations</key>\s*<array>[\s\S]*?</array>'),
    '<key>CFBundleLocalizations</key>\n\t<array>\n${langs.map((l) => '\t\t<string>$l</string>').join('\n')}\n\t</array>',
  );
  // Varsayılan (Base) metin İngilizce; diğer diller InfoPlist.strings'ten gelir.
  plist = plist.replaceFirstMapped(
    RegExp(r'(<key>NSUserTrackingUsageDescription</key>\s*<string>)[\s\S]*?(</string>)'),
    (m) => '${m[1]}$attEn${m[2]}',
  );
  plistF.writeAsStringSync(plist);

  final pbxF = File('$root/ios/Runner.xcodeproj/project.pbxproj');
  var pbx = pbxF.readAsStringSync();
  final group = xid('InfoPlist.strings.group'), build = xid('InfoPlist.strings.build');
  // Eski üretilmiş satırları temizle.
  pbx = pbx.split('\n').where((l) => !l.contains('/* rythmo-i18n */')).join('\n');
  pbx = pbx.replaceAll(RegExp(r'\t\t' + group + r' /\* InfoPlist\.strings \*/ = \{[\s\S]*?\n\t\t\};\n'), '');
  String fileRef(String code) => '\t\t${xid('InfoPlist.strings.$code')} /* $code */ = {isa = PBXFileReference; lastKnownFileType = text.plist.strings; name = $code; path = $code.lproj/InfoPlist.strings; sourceTree = "<group>"; }; /* rythmo-i18n */';
  pbx = pbx.replaceFirst('/* End PBXFileReference section */', '${langs.map(fileRef).join('\n')}\n/* End PBXFileReference section */');
  pbx = pbx.replaceFirst('/* End PBXBuildFile section */',
      '\t\t$build /* InfoPlist.strings in Resources */ = {isa = PBXBuildFile; fileRef = $group /* InfoPlist.strings */; }; /* rythmo-i18n */\n/* End PBXBuildFile section */');
  pbx = pbx.replaceFirst('/* End PBXVariantGroup section */',
      '\t\t$group /* InfoPlist.strings */ = {\n\t\t\tisa = PBXVariantGroup;\n\t\t\tchildren = (\n${langs.map((c) => '\t\t\t\t${xid('InfoPlist.strings.$c')} /* $c */,').join('\n')}\n\t\t\t);\n\t\t\tname = InfoPlist.strings;\n\t\t\tsourceTree = "<group>";\n\t\t};\n/* End PBXVariantGroup section */');
  // Runner grubuna ve Resources aşamasına ekle.
  pbx = pbx.replaceFirst(
      '\t\t\t\t97C146FF1CF9000F007C117D /* LaunchScreen.storyboard */,', '\t\t\t\t97C146FF1CF9000F007C117D /* LaunchScreen.storyboard */,\n\t\t\t\t$group /* InfoPlist.strings */, /* rythmo-i18n */');
  pbx = pbx.replaceFirst('\t\t\t\t97C146FC1CF9000F007C117D /* Main.storyboard in Resources */,',
      '\t\t\t\t97C146FC1CF9000F007C117D /* Main.storyboard in Resources */,\n\t\t\t\t$build /* InfoPlist.strings in Resources */, /* rythmo-i18n */');
  pbx = pbx.replaceFirst(RegExp(r'knownRegions = \([\s\S]*?\);'),
      'knownRegions = (\n${['Base', ...langs].map((l) => '\t\t\t\t"$l",').join('\n')}\n\t\t\t);');
  pbxF.writeAsStringSync(pbx);
  stdout.writeln('iOS: ${langs.length} .lproj, Info.plist ve Xcode projesi güncellendi');

  // 4) Android.
  final res = '$root/android/app/src/main/res/xml';
  Directory(res).createSync(recursive: true);
  File('$res/locales_config.xml').writeAsStringSync(
    '<?xml version="1.0" encoding="utf-8"?>\n<!-- tool/i18n_apply.dart tarafından üretilir. -->\n<locale-config xmlns:android="http://schemas.android.com/apk/res/android">\n'
    '${langs.map((l) => '    <locale android:name="$l"/>').join('\n')}\n</locale-config>\n',
  );
  final manF = File('$root/android/app/src/main/AndroidManifest.xml');
  var man = manF.readAsStringSync();
  if (!man.contains('android:localeConfig')) {
    man = man.replaceFirst('<application', '<application\n        android:localeConfig="@xml/locales_config"');
  }
  manF.writeAsStringSync(man);
  stdout.writeln('Android: locales_config.xml (${langs.length} dil)');
  stdout.writeln(enc.convert({'att': att.length}));
}
