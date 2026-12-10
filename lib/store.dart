import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart' hide Store;
import 'ads.dart';
import 'config.dart';
import 'l10n.dart';
import 'state.dart';

/// RevenueCat aboneliklerinin tek merkezi. Pro durumu buradan [Progress.pro]'ya yazılır.
/// RevenueCat panelinde: entitlement = "ritmo_pro", current offering içinde
/// $rc_weekly, $rc_monthly, $rc_annual paketleri. Ürün kimlikleri ve fiyatlar koda yazılmaz.
class Store extends ChangeNotifier {
  Store._();
  static final Store i = Store._();

  Offering? offering;

  /// Son gelen abonelik bilgisi: teklifler yüklendikten sonra kurucu üyelik tekrar değerlendirilir.
  CustomerInfo? _info;

  /// Tanıtım teklifi (App Store'da indirimli ilk dönem ya da ücretsiz deneme) bu kullanıcıya uygulanacak ürünler.
  /// Normal fiyat [StoreProduct.priceString]'dedir; indirim yalnızca [StoreProduct.introductoryPrice]'ta görünür.
  Set<String> introEligible = const {};
  bool available = false;
  bool loading = true;
  bool busy = false;

  /// Kullanıcıya gösterilecek son hata (iptalde null kalır).
  String? message;

  bool get isPro => Progress.i.pro;

  /// Yapılandırma bir kez yapılır; satın almayla ilgili her çağrı önce bunu bekler.
  Completer<bool>? _ready;

  Package? package(PackageType type) {
    final o = offering;
    if (o == null) return null;
    for (final p in o.availablePackages) {
      if (p.packageType == type) return p;
    }
    return null;
  }

  /// Ayrı indirimli yıllık teklif paketi; yoksa ya da normal yıllıktan ucuz değilse null.
  Package? get promo {
    final o = offering;
    if (o == null) return null;
    Package? found;
    for (final p in o.availablePackages) {
      if (p.identifier == Cfg.promoPackage) found = p;
    }
    final regular = package(PackageType.annual)?.storeProduct;
    if (found == null || regular == null || regular.price <= 0) return found;
    return found.storeProduct.price < regular.price ? found : null;
  }

  Future<bool> _configured() => _ready?.future ?? Future.value(false);

  Future<void> init() async {
    if (_ready != null) return;
    final ready = _ready = Completer<bool>();
    final key = Cfg.isIos ? Cfg.rcApple : Cfg.rcGoogle;
    if (key.isEmpty || kIsWeb) {
      ready.complete(false);
      loading = false;
      notifyListeners();
      return;
    }
    try {
      await Purchases.setLogLevel(kDebugMode ? LogLevel.debug : LogLevel.warn);
      await Purchases.configure(PurchasesConfiguration(key));
      Purchases.addCustomerInfoUpdateListener(_apply);
      ready.complete(true);
    } catch (_) {
      ready.complete(false);
      loading = false;
      notifyListeners();
      return;
    }
    await refresh();
  }

  /// Abonelik durumunu ve teklifleri yeniler (açılışta ve uygulama öne geldiğinde).
  Future<void> refresh() async {
    if (!await _configured()) return;
    if (offering == null) {
      // Paywall'daki "Tekrar dene" basınca bekleme göstergesi görünsün.
      loading = true;
      notifyListeners();
    }
    try {
      _apply(await Purchases.getCustomerInfo());
    } catch (_) {}
    try {
      final offerings = await Purchases.getOfferings();
      offering = offerings.current;
    } catch (_) {}
    await _checkIntro();
    if (_info case final info?) _apply(info);
    available = offering != null && offering!.availablePackages.isNotEmpty;
    loading = false;
    notifyListeners();
  }

  /// Hangi ürünlerde indirimli ilk dönem gösterileceğini mağazaya sorar. Apple teklifi yalnızca ilk kez
  /// abone olana verir; daha önce abone olmuş kullanıcıya indirimli fiyat gösterilmez (App Store 3.1.2).
  /// Durum bilinemezse (henüz hiç satın alması olmayan yeni kullanıcı) teklif gösterilir: Apple da öyle uygular.
  Future<void> _checkIntro() async {
    final ids = [
      for (final p in offering?.availablePackages ?? const <Package>[])
        if (p.storeProduct.introductoryPrice != null) p.storeProduct.identifier
    ];
    if (ids.isEmpty) {
      introEligible = const {};
      return;
    }
    try {
      final m = await Purchases.checkTrialOrIntroductoryPriceEligibility(ids);
      introEligible = {
        for (final id in ids)
          if (m[id]?.status != IntroEligibilityStatus.introEligibilityStatusIneligible &&
              m[id]?.status != IntroEligibilityStatus.introEligibilityStatusNoIntroOfferExists)
            id
      };
    } catch (_) {
      introEligible = ids.toSet();
    }
  }

  /// Bu pakette kullanıcıya şimdi uygulanacak tanıtım teklifi; yoksa null.
  /// Normal fiyattan ucuz olmayan "teklif" (mağazada yanlış girilmiş fiyat) indirim diye gösterilmez.
  IntroductoryPrice? introFor(Package p) {
    if (!introEligible.contains(p.storeProduct.identifier)) return null;
    final intro = p.storeProduct.introductoryPrice;
    if (intro == null || !isRealDiscount(intro, p.storeProduct, p.packageType)) return null;
    return intro;
  }

  /// Tanıtım fiyatı, aynı süre için normal fiyattan gerçekten ucuz mu (aylık karşılığı üzerinden).
  @visibleForTesting
  static bool isRealDiscount(IntroductoryPrice intro, StoreProduct p, PackageType type) {
    if (intro.price <= 0) return true; // ücretsiz deneme
    if (p.price <= 0) return false;
    double months(PeriodUnit u) => switch (u) {
          PeriodUnit.year => 12,
          PeriodUnit.month => 1,
          PeriodUnit.week => 7 / 30,
          PeriodUnit.day => 1 / 30,
          PeriodUnit.unknown => 0,
        };
    final regular = switch (type) {
      PackageType.annual => 12.0,
      PackageType.sixMonth => 6.0,
      PackageType.threeMonth => 3.0,
      PackageType.twoMonth => 2.0,
      PackageType.monthly => 1.0,
      PackageType.weekly => 7 / 30,
      _ => 0.0,
    };
    final introMonths = months(intro.periodUnit) * intro.periodNumberOfUnits;
    if (regular <= 0 || introMonths <= 0) return intro.price < p.price;
    return intro.price / introMonths < p.price / regular;
  }

  /// Kurucu üye teklifiyle alınmış aktif abonelik var mı.
  bool _isFounder(CustomerInfo info) {
    if (info.entitlements.all[Cfg.founderEntitlement]?.isActive == true) return true;
    final ids = <String>{Cfg.promoProduct};
    for (final p in offering?.availablePackages ?? const <Package>[]) {
      if (p.identifier == Cfg.promoPackage) ids.add(p.storeProduct.identifier.split(':').first);
    }
    // Android'de kimlik "ürün:temel-plan" biçiminde gelir.
    return info.activeSubscriptions.any((s) => ids.contains(s.split(':').first));
  }

  void _apply(CustomerInfo info) {
    _info = info;
    final active = info.entitlements.all[Cfg.entitlement]?.isActive == true;
    Progress.i.setPro(active);
    Progress.i.setFounder(active && _isFounder(info));
    // Açılışta önbellekteki Pro yüzünden reklamlar başlatılmamış olabilir; abonelik bittiyse şimdi başlat.
    if (!Progress.i.pro) Ads.i.init();
  }

  String _errorText(PurchasesErrorCode code) => switch (code) {
        PurchasesErrorCode.networkError || PurchasesErrorCode.offlineConnectionError =>
          t('İnternet bağlantını kontrol et ve tekrar dene.', 'No internet connection. Connect and try again.'),
        PurchasesErrorCode.purchaseNotAllowedError =>
          t('Bu cihazda satın alma izni kapalı (Ekran Süresi > İçerik Kısıtlamaları).', 'Purchases are not allowed on this device (Screen Time > Content Restrictions).'),
        PurchasesErrorCode.paymentPendingError =>
          t('Ödeme onay bekliyor. Onay gelir gelmez Pro açılır.', 'The payment is pending. Pro unlocks automatically once it is approved.'),
        PurchasesErrorCode.productAlreadyPurchasedError =>
          t('Bu ürün zaten satın alınmış. "Satın alımları geri yükle"ye dokun.', 'You already own this. Tap "Restore purchases".'),
        PurchasesErrorCode.storeProblemError =>
          t('App Store şu an yanıt vermiyor. Biraz sonra tekrar dene.', 'The App Store is not responding right now. Please try again shortly.'),
        _ => t('İşlem tamamlanamadı. Tekrar dene.', 'The purchase could not be completed. Please try again.'),
      };

  /// true: Pro açıldı. İptal sessizce false döner.
  Future<bool> buy(Package p) async {
    if (busy || !await _configured()) return false;
    busy = true;
    message = null;
    notifyListeners();
    try {
      final result = await Purchases.purchase(PurchaseParams.package(p));
      _apply(result.customerInfo);
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code != PurchasesErrorCode.purchaseCancelledError) message = _errorText(code);
    } catch (_) {
      message = _errorText(PurchasesErrorCode.unknownError);
    }
    busy = false;
    notifyListeners();
    return isPro;
  }

  /// true: geri yüklenen bir Pro bulundu.
  Future<bool> restore() async {
    if (busy || !await _configured()) return false;
    busy = true;
    message = null;
    notifyListeners();
    try {
      _apply(await Purchases.restorePurchases());
      if (!isPro) message = t('Bu mağaza hesabında geri yükleyebileceğin bir Pro üyeliği bulamadık.', 'No Pro membership was found to restore on this store account.');
    } on PlatformException catch (e) {
      message = _errorText(PurchasesErrorHelper.getErrorCode(e));
    } catch (_) {
      message = _errorText(PurchasesErrorCode.unknownError);
    }
    busy = false;
    notifyListeners();
    return isPro;
  }
}
