// Rhythmo platform ayarları. `flutter create` sonrası bir kez çalıştırılır:
//   dart tool/platform_setup.dart
// Yaptıkları:
//  Android: uygulama adı, INTERNET + AD_ID izni, AdMob uygulama kimliği, minSdk 24, url_launcher sorgusu, R8 keep kuralları
//  iOS:     uygulama adı, AdMob kimliği, SKAdNetwork, izleme açıklaması, iOS 15 hedefi
// Tekrar çalıştırmak güvenlidir (zaten yapılmış değişikliği ikinci kez yapmaz).
import 'dart:io';

const appName = 'Rhythmo';
const admobAndroid = 'ca-app-pub-7480771330660307~5800771297';
const admobIos = 'ca-app-pub-7480771330660307~9740016301';

int _problems = 0;

String? _read(String path) {
  final f = File(path);
  return f.existsSync() ? f.readAsStringSync() : null;
}

void _ok(String m) => stdout.writeln('  [ok] $m');
void _warn(String m) {
  _problems++;
  stdout.writeln('  [!!] $m');
}

void androidManifest() {
  const path = 'android/app/src/main/AndroidManifest.xml';
  var s = _read(path);
  if (s == null) return _warn('$path yok. Önce flutter create çalışmalı.');

  // Uygulama adı
  s = s.replaceFirst(RegExp(r'android:label="[^"]*"'), 'android:label="$appName"');

  // İzinler
  if (!s.contains('android.permission.INTERNET')) {
    s = s.replaceFirst('<application', '<uses-permission android:name="android.permission.INTERNET"/>\n    <application');
  }
  if (!s.contains('com.google.android.gms.permission.AD_ID')) {
    s = s.replaceFirst('<application', '<uses-permission android:name="com.google.android.gms.permission.AD_ID"/>\n    <application');
  }

  // AdMob uygulama kimliği
  if (!s.contains('com.google.android.gms.ads.APPLICATION_ID')) {
    s = s.replaceFirstMapped(
      RegExp(r'<application([^>]*)>'),
      (m) => '<application${m[1]}>\n        <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="$admobAndroid"/>',
    );
  }

  // Bağlantı açma (Android 11+ paket görünürlüğü)
  if (!s.contains('<queries>')) {
    s = s.replaceFirst(
      '</manifest>',
      '    <queries>\n        <intent>\n            <action android:name="android.intent.action.VIEW"/>\n            <data android:scheme="https"/>\n        </intent>\n    </queries>\n</manifest>',
    );
  }
  File(path).writeAsStringSync(s);
  _ok('AndroidManifest.xml');
}

void androidGradle() {
  var done = false;
  for (final path in ['android/app/build.gradle.kts', 'android/app/build.gradle']) {
    var s = _read(path);
    if (s == null) continue;
    final before = s;
    // minSdk 24 (google_mobile_ads için gerekli)
    s = s.replaceAllMapped(RegExp(r'minSdk(Version)?(\s*=\s*|\s+)(flutter\.minSdkVersion|\d+)'), (m) {
      final v = int.tryParse(m[3]!);
      if (v != null && v >= 24) return m[0]!;
      return 'minSdk${m[1] ?? ''}${m[2]}24';
    });
    File(path).writeAsStringSync(s);
    if (s != before) {
      _ok('$path: minSdk 24');
    } else if (RegExp(r'minSdk(Version)?\s*(=\s*|\s+)(2[4-9]|[3-9]\d)').hasMatch(s)) {
      _ok('$path: minSdk zaten 24 veya üstü');
    } else {
      _warn('$path içinde minSdk satırı bulunamadı. Elle 24 yap: minSdk = 24');
    }
    done = true;
    final id = RegExp(r'applicationId\s*=?\s*"([^"]+)"').firstMatch(s)?.group(1);
    if (id != 'com.grkmcomert.rythmo') _warn('applicationId "$id", beklenen com.grkmcomert.rythmo');
    break;
  }
  if (!done) _warn('android/app/build.gradle(.kts) bulunamadı.');
}

/// R8 keep kuralları: WorkManager (reklam SDK'sı kullanır) Room veritabanını reflection ile açar.
/// Kural yoksa release derleme açılışta çöker ve ekran beyaz kalır.
void androidProguard() {
  const rules = 'android/app/proguard-rules.pro';
  File(rules).writeAsStringSync(
    '# WorkManager (reklam SDK\'sı kullanır) Room veritabanını reflection ile açar; R8 silerse uygulama açılışta çöker.\n'
    '-keep class * extends androidx.room.RoomDatabase { <init>(); }\n'
    '-keep class androidx.work.impl.WorkDatabase_Impl { *; }\n',
  );
  const path = 'android/app/build.gradle.kts';
  var s = _read(path);
  if (s == null) return _warn('$path yok, proguard-rules.pro release ayarına elle eklenmeli.');
  if (!s.contains('proguard-rules.pro')) {
    s = s.replaceFirst(
      'signingConfig = signingConfigs.getByName("debug")',
      'signingConfig = signingConfigs.getByName("debug")\n            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")',
    );
    if (!s.contains('proguard-rules.pro')) return _warn('$path release bloğu bulunamadı, proguard-rules.pro elle eklenmeli.');
    File(path).writeAsStringSync(s);
  }
  _ok('proguard-rules.pro');
}

/// Günlük hatırlatmalar (flutter_local_notifications): yeniden başlatmada yeniden zamanlama,
/// zamanlanmış bildirim alıcıları, desugaring ve durum çubuğu için tek renkli ikon.
void androidNotifications() {
  const manifest = 'android/app/src/main/AndroidManifest.xml';
  var s = _read(manifest);
  if (s == null) return _warn('$manifest yok.');
  if (!s.contains('android.permission.RECEIVE_BOOT_COMPLETED')) {
    s = s.replaceFirst('<application', '<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>\n    <application');
  }
  if (!s.contains('ScheduledNotificationReceiver')) {
    s = s.replaceFirst(
      '</application>',
      '    <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />\n'
          '        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">\n'
          '            <intent-filter>\n'
          '                <action android:name="android.intent.action.BOOT_COMPLETED"/>\n'
          '                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>\n'
          '                <action android:name="android.intent.action.QUICKBOOT_POWERON" />\n'
          '                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>\n'
          '            </intent-filter>\n'
          '        </receiver>\n'
          '    </application>',
    );
  }
  File(manifest).writeAsStringSync(s);

  const gradle = 'android/app/build.gradle.kts';
  var g = _read(gradle);
  if (g == null) return _warn('$gradle yok, desugaring elle açılmalı.');
  if (!g.contains('isCoreLibraryDesugaringEnabled')) {
    g = g.replaceFirst('compileOptions {', 'compileOptions {\n        isCoreLibraryDesugaringEnabled = true');
  }
  if (!g.contains('desugar_jdk_libs')) {
    g = g.replaceFirst(RegExp(r'\nflutter \{'), '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n\nflutter {');
  }
  File(gradle).writeAsStringSync(g);

  // Bildirim ikonu Android'de yalnızca saydamlıkla çizilir: düz beyaz kalp silüeti.
  Directory('android/app/src/main/res/drawable').createSync(recursive: true);
  File('android/app/src/main/res/drawable/ic_stat_pulse.xml').writeAsStringSync('''<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#FFFFFFFF"
        android:pathData="M12,21.35l-1.45,-1.32C5.4,15.36 2,12.28 2,8.5 2,5.42 4.42,3 7.5,3c1.74,0 3.41,0.81 4.5,2.09C13.09,3.81 14.76,3 16.5,3 19.58,3 22,5.42 22,8.5c0,3.78 -3.4,6.86 -8.55,11.54L12,21.35z"/>
</vector>
''');
  _ok('bildirimler: izin, alıcılar, desugaring, ikon');
}

/// plist'in en dıştaki </dict> etiketinden önce ekler (iç içe sözlükler olabilir).
String _addToRoot(String src, String block) {
  final i = src.lastIndexOf('</dict>');
  return src.substring(0, i) + block + src.substring(i);
}

void iosPlist() {
  const path = 'ios/Runner/Info.plist';
  var s = _read(path);
  if (s == null) return _warn('$path yok. Önce flutter create çalışmalı.');

  String setString(String src, String key, String value) {
    final re = RegExp('(<key>$key</key>\\s*<string>)[^<]*(</string>)');
    if (re.hasMatch(src)) return src.replaceFirstMapped(re, (m) => '${m[1]}$value${m[2]}');
    return _addToRoot(src, '\t<key>$key</key>\n\t<string>$value</string>\n');
  }

  s = setString(s, 'CFBundleDisplayName', appName);
  s = setString(s, 'CFBundleName', appName);
  s = setString(s, 'GADApplicationIdentifier', admobIos);
  // Varsayılan metin İngilizce; diğer 44 dil iOS tarafından <kod>.lproj/InfoPlist.strings dosyalarından okunur.
  s = setString(s, 'NSUserTrackingUsageDescription',
      'Used to show you more relevant ads in the free version; the app works the same if you decline.');

  // Yalnızca standart HTTPS kullanılıyor: TestFlight her yüklemede şifreleme sorusu sormasın.
  if (!s.contains('ITSAppUsesNonExemptEncryption')) {
    s = _addToRoot(s, '\t<key>ITSAppUsesNonExemptEncryption</key>\n\t<false/>\n');
  }
  // App Store sayfasında Türkçe ve İngilizce görünsün.
  if (!s.contains('CFBundleLocalizations')) {
    s = _addToRoot(s, '\t<key>CFBundleLocalizations</key>\n\t<array>\n\t\t<string>en</string>\n\t\t<string>tr</string>\n\t</array>\n');
  }

  // Uygulama yalnızca dikey çalışır (main.dart da kilitler); iPhone yan tutulsa da açılış ekranı dönmesin.
  s = s.replaceFirstMapped(RegExp(r'(<key>UISupportedInterfaceOrientations</key>\s*<array>)[\s\S]*?(</array>)'),
      (m) => '${m[1]}\n\t\t<string>UIInterfaceOrientationPortrait</string>\n\t${m[2]}');

  if (!s.contains('SKAdNetworkItems')) {
    s = _addToRoot(
      s,
      '\t<key>SKAdNetworkItems</key>\n\t<array>\n\t\t<dict>\n\t\t\t<key>SKAdNetworkIdentifier</key>\n\t\t\t<string>cstr6suwn9.skadnetwork</string>\n\t\t</dict>\n\t</array>\n',
    );
  }
  File(path).writeAsStringSync(s);
  _ok('Info.plist');
}

void iosTarget() {
  final pod = _read('ios/Podfile');
  if (pod != null) {
    // Yalnızca satır içi boşluk: \s satır sonunu da yutup satırı üstteki yorumun içine kaydırıyordu.
    final out = pod.replaceFirst(RegExp(r"^#?[ \t]*platform :ios, '[0-9.]+'", multiLine: true), "platform :ios, '15.0'");
    File('ios/Podfile').writeAsStringSync(out);
    _ok("Podfile: platform :ios, '15.0'");
  } else {
    // Flutter tüm eklentileri Swift Package Manager ile kuruyor; Podfile eklemek CocoaPods ile çakışıp
    // "sandbox is not in sync with the Podfile.lock" hatasıyla derlemeyi bozar. iOS hedefi pbxproj'dan gelir.
    stdout.writeln('  [i] Podfile yok: eklentiler Swift Package Manager ile kurulur (Podfile ekleme).');
  }
  const pbx = 'ios/Runner.xcodeproj/project.pbxproj';
  final s = _read(pbx);
  if (s != null) {
    // Yalnızca iPhone: arayüz dikey telefon için; iPad desteği App Store'da ayrı iPad ekran görüntüleri ister.
    File(pbx).writeAsStringSync(s
        .replaceAll(RegExp(r'IPHONEOS_DEPLOYMENT_TARGET = [0-9.]+;'), 'IPHONEOS_DEPLOYMENT_TARGET = 15.0;')
        .replaceAll('TARGETED_DEVICE_FAMILY = "1,2";', 'TARGETED_DEVICE_FAMILY = 1;'));
    _ok('project.pbxproj: iOS 15.0, yalnızca iPhone');
    if (!s.contains('PRODUCT_BUNDLE_IDENTIFIER = com.grkmcomert.rythmo;')) _warn('Bundle id com.grkmcomert.rythmo görünmüyor. Xcode > Runner > General bölümünden kontrol et.');
  }
}

void main() {
  stdout.writeln('Rhythmo platform ayarları uygulanıyor...');
  stdout.writeln('Android');
  androidManifest();
  androidGradle();
  androidProguard();
  androidNotifications();
  stdout.writeln('iOS');
  iosPlist();
  iosTarget();
  stdout.writeln(_problems == 0 ? '\nHepsi tamam.' : '\n$_problems uyarı var, yukarıdaki [!!] satırlarına bak.');
}
