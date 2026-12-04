import 'dart:async';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'config.dart';
import 'state.dart';

/// AdMob: banner (alt çubuğun üstünde) ve ödüllü geçiş reklamı (kullanıcı onayıyla).
/// Rhythmo Pro üyelerine hiçbir reklam gösterilmez ve yüklenmez.
class Ads extends ChangeNotifier {
  Ads._();
  static final Ads i = Ads._();

  bool _inited = false;
  RewardedInterstitialAd? _rw;
  bool _loading = false;

  bool get rewardedReady => _rw != null && !Progress.i.pro;

  /// Önce AB kullanıcıları için onay formu (UMP), iOS'ta izleme izni (ATT), sonra reklam SDK'sı.
  /// Pro üye reklam görmediği için hiçbir izin sorulmaz.
  Future<void> init() async {
    if (kIsWeb || _inited || Progress.i.pro) return;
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
    await _askTracking();
    try {
      await MobileAds.instance.initialize();
      _inited = true;
      loadRewarded();
    } catch (_) {}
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
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_requested && !Progress.i.pro && !kIsWeb) {
      _requested = true;
      _load();
    }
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
          if (mounted) setState(() => _ad = null);
        },
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  void dispose() {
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
