import 'dart:async';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'config.dart';
import 'state.dart';
import 'usage.dart';

/// AdMob: banner (alt çubuğun üstünde) ve ödüllü geçiş reklamı (kullanıcı onayıyla).
/// Rhythmo Pro üyelerine hiçbir reklam gösterilmez ve yüklenmez.
class Ads extends ChangeNotifier {
  Ads._();
  static final Ads i = Ads._();

  bool _inited = false;
  bool _starting = false;
  RewardedInterstitialAd? _rw;
  bool _loading = false;

  bool get rewardedReady => _rw != null && !Progress.i.pro;

  /// Onay (UMP) + ATT + SDK başlatma bitti ve reklam istenebilir. Banner bunu bekler.
  bool get ready => _inited && !Progress.i.pro;

  /// AB/İngiltere gibi bölgelerde Google, kullanıcının reklam onayını sonradan değiştirebileceği
  /// bir giriş noktası ister (UMP "privacy options"). Gerekliyse Profil'de düğme görünür.
  bool privacyOptionsRequired = false;

  Future<void> _refreshPrivacyOptions() async {
    try {
      final s = await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
      privacyOptionsRequired = s == PrivacyOptionsRequirementStatus.required;
      notifyListeners();
    } catch (_) {}
  }

  /// Reklam onayı formunu yeniden açar (Profil > Reklam gizlilik tercihleri).
  Future<void> showPrivacyOptions() async {
    final done = Completer<void>();
    try {
      ConsentForm.showPrivacyOptionsForm((FormError? e) {
        if (!done.isCompleted) done.complete();
      });
      await done.future.timeout(const Duration(minutes: 5), onTimeout: () {});
    } catch (_) {}
    await _refreshPrivacyOptions();
  }

  /// Google'ın onay servisi kullanıcının bölgesini bilir: kullanım ölçümü de izin kararını buna göre verir.
  Future<void> _tellUsageRegion() async {
    try {
      final s = await ConsentInformation.instance.getConsentStatus();
      if (s == ConsentStatus.unknown) return;
      await Usage.i.setRegion(mustAsk: s != ConsentStatus.notRequired);
    } catch (_) {}
  }

  /// Önce AB kullanıcıları için onay formu (UMP), iOS'ta izleme izni (ATT), sonra reklam SDK'sı.
  /// Pro üye reklam görmediği için hiçbir izin sorulmaz.
  Future<void> init() async {
    if (kIsWeb || _inited || _starting || Progress.i.pro) return;
    _starting = true;
    try {
      final done = Completer<void>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () {
          ConsentForm.loadAndShowConsentFormIfRequired((FormError? e) {
            if (!done.isCompleted) done.complete();
          });
        },
        (FormError e) {
          if (!done.isCompleted) done.complete();
        },
      );
      await done.future.timeout(const Duration(seconds: 12), onTimeout: () {});
    } catch (_) {}
    await _tellUsageRegion();
    await _refreshPrivacyOptions();
    await _askTracking();
    try {
      // Onay alınmadan (ör. AB'de ilk açılış çevrimdışı) reklam istenmez; uygulama öne gelince tekrar denenir.
      if (await ConsentInformation.instance.canRequestAds()) {
        await MobileAds.instance.initialize();
        _inited = true;
        loadRewarded();
        notifyListeners();
      }
    } catch (_) {}
    _starting = false;
  }

  /// iOS izleme izni. App Privacy'de reklam kimliği "tracking" olarak bildirildiği için sorulması zorunlu.
  /// Uygulama tam aktif olmadan istenirse iOS pencereyi göstermez; açılış ekranı bitene kadar beklenir.
  Future<void> _askTracking() async {
    if (!Cfg.isIos) return;
    try {
      if (await AppTrackingTransparency.trackingAuthorizationStatus != TrackingStatus.notDetermined) return;
      await Future<void>.delayed(const Duration(seconds: 3));
      if (Progress.i.pro) return;
      await AppTrackingTransparency.requestTrackingAuthorization();
    } catch (_) {}
  }

  void loadRewarded() {
    if (!_inited || Progress.i.pro || _rw != null || _loading) return;
    _loading = true;
    RewardedInterstitialAd.load(
      adUnitId: Cfg.rewardedId,
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _rw = ad;
          _loading = false;
          notifyListeners();
        },
        onAdFailedToLoad: (e) {
          _loading = false;
        },
      ),
    );
  }

  /// Reklamı gösterir. Kullanıcı ödülü hak ettiyse true döner.
  Future<bool> showRewarded() async {
    final ad = _rw;
    if (ad == null || Progress.i.pro) {
      loadRewarded();
      return false;
    }
    _rw = null;
    notifyListeners();
    final result = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        loadRewarded();
        if (!result.isCompleted) result.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        a.dispose();
        loadRewarded();
        if (!result.isCompleted) result.complete(false);
      },
    );
    try {
      await ad.show(onUserEarnedReward: (view, reward) => earned = true);
    } catch (_) {
      if (!result.isCompleted) result.complete(false);
    }
    return result.future;
  }
}

/// Ana ekranların altındaki uyarlanabilir banner. Pro üyede görünmez.
class BannerSlot extends StatefulWidget {
  const BannerSlot({super.key});
  @override
  State<BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<BannerSlot> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _requesting = false;
  Timer? _retry;

  @override
  void initState() {
    super.initState();
    Ads.i.addListener(_maybeLoad);
    Progress.i.addListener(_maybeLoad);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoad());
  }

  /// Banner yalnızca onay ve SDK hazır olunca yüklenir (önceden istemek AB onayı ve ATT kurallarına aykırı).
  void _maybeLoad() {
    if (!mounted || kIsWeb || _ad != null || _requesting || _retry != null) return;
    if (!Ads.i.ready) return;
    _requesting = true;
    _load().catchError((Object _) {}).whenComplete(() => _requesting = false);
  }

  Future<void> _load() async {
    final width = MediaQuery.of(context).size.width.truncate();
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
    if (size == null || !mounted) return;
    final ad = BannerAd(
      adUnitId: Cfg.bannerId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (a) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (a, e) {
          a.dispose();
          if (!mounted) return;
          setState(() {
            _ad = null;
            _loaded = false;
          });
          // Çevrimdışı ya da envanter yoksa bir dakika sonra yeniden dene.
          _retry = Timer(const Duration(seconds: 60), () {
            _retry = null;
            _maybeLoad();
          });
        },
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  void dispose() {
    Ads.i.removeListener(_maybeLoad);
    Progress.i.removeListener(_maybeLoad);
    _retry?.cancel();
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (_, __) {
        final ad = _ad;
        if (Progress.i.pro || ad == null || !_loaded) return const SizedBox.shrink();
        return Container(
          color: Colors.white,
          width: double.infinity,
          height: ad.size.height.toDouble(),
          alignment: Alignment.center,
          child: SizedBox(width: ad.size.width.toDouble(), height: ad.size.height.toDouble(), child: AdWidget(ad: ad)),
        );
      },
    );
  }
}
