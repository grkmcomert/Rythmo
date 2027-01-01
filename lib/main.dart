import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'ads.dart';
import 'audio.dart';
import 'cloud.dart';
import 'config.dart';
import 'l10n.dart';
import 'reminders.dart';
import 'screens_home.dart';
import 'state.dart';
import 'store.dart';
import 'tablet.dart';
import 'theme.dart';
import 'usage.dart';

/// Açılış adımı takılsa ya da hata verse bile runApp'e ulaşılır; yoksa ekran beyaz kalır.
Future<void> _safe(Future<void> Function() f) async {
  try {
    await f().timeout(const Duration(seconds: 3));
  } catch (_) {}
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Telefon dikey kilitli. iPad her yöne döner (çoklu görev için Apple bunu ister); düzeni TabletFrame kurar.
  final view = WidgetsBinding.instance.platformDispatcher.views.firstOrNull;
  final tablet = view != null && TabletFrame.isTablet(view.physicalSize / view.devicePixelRatio);
  if (!tablet) await _safe(() => SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]));
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));
  await _safe(Progress.i.load);
  await _safe(Lang.i.load);
  await _safe(Usage.i.load);
  runApp(const RythmoApp());
  // Ses ve ağ servisleri arka planda başlar; hata verirse uygulama yine çalışır.
  // Cloud.init sıralamayı da açılış ekranı sürerken önden yükler (beklenmez, çevrimdışıysa atlanır).
  Audio.init();
  Store.i.init();
  Cloud.init();
  Ads.i.init();
  Reminders.init().then((_) => Reminders.schedule());
}

class RythmoApp extends StatefulWidget {
  const RythmoApp({super.key});
  @override
  State<RythmoApp> createState() => _RythmoAppState();
}

class _RythmoAppState extends State<RythmoApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Audio.resumeMusic();
      Cloud.sync().then((_) => Cloud.prefetch());
      Store.i.refresh();
      // Açılışta reklam onayı alınamadıysa (çevrimdışı) şimdi tekrar dene; Pro'da ya da başlatılmışsa hiçbir şey yapmaz.
      Ads.i.init();
      Reminders.schedule();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      Audio.pauseMusic();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dil değişince tüm uygulama yeniden kurulur; Arapça, İbranice ve Urducada düzen sağdan sola döner.
    return AnimatedBuilder(
      animation: Lang.i,
      builder: (context, _) => MaterialApp(
        title: Cfg.appName,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: Lang.i.current.locale,
        supportedLocales: [for (final l in kLangs) l.locale],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) {
          final content = reviewingLocale(Lang.i.code)
              ? Banner(
                  message: 'DRAFT',
                  location: BannerLocation.topEnd,
                  child: child!,
                )
              : child!;
          if (!kIsWeb) return TabletFrame(child: content);
          final media = MediaQuery.of(context);
          final width = media.size.width.clamp(0.0, 480.0).toDouble();
          return ColoredBox(
            color: C.bg,
            child: Center(child: SizedBox(
              width: width,
              child: MediaQuery(data: media.copyWith(size: Size(width, media.size.height)), child: content),
            )),
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}
