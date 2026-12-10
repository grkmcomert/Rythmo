import 'package:flutter/foundation.dart';

/// Tüm anahtarlar ve kimlikler tek yerde.
class Cfg {
  Cfg._();

  static const appName = 'Rhythmo';

  // ── RevenueCat ──────────────────────────────────────────────
  /// iOS public API key.
  static const rcApple = 'appl_rZENypdbjsSNnYjUlAYAKvbOPRp';

  /// Android public API key (RevenueCat > Project > API keys > Google Play, "goog_" ile başlar).
  /// Boş bırakılırsa Android'de satın alma kapalı kalır, reklamsız/Pro açılamaz.
  static const rcGoogle = '';

  /// RevenueCat'teki entitlement tanımlayıcısı. Pro: entitlements["ritmo_pro"].isActive.
  static const entitlement = 'ritmo_pro';

  /// Ayrı, indirimli yıllık teklif: RevenueCat'te current offering'e bu tanımlayıcıyla eklenen Custom paket.
  /// Ürünü App Store Connect'te normal yıllıkla aynı abonelik grubunda ayrı bir yıllık abonelik olarak açılır.
  static const promoPackage = 'promo_annual';

  /// Kurucu üye ayrıcalıkları bu ürünlerden biri aktifken açılır: App Store'daki ürün kimliği ya da
  /// RevenueCat'te yalnızca bu ürüne bağlı ek entitlement. (Paket yüklendiyse ürün kimliği oradan da okunur.)
  static const promoProduct = 'rythmo.yearly.founder';
  static const founderEntitlement = 'ritmo_founder';

  // ── AdMob ───────────────────────────────────────────────────
  static const _androidBanner = 'ca-app-pub-7480771330660307/1051133800';
  static const _androidRewarded = 'ca-app-pub-7480771330660307/5727996980';
  static const _iosBanner = 'ca-app-pub-7480771330660307/8426934631';
  static const _iosRewarded = 'ca-app-pub-7480771330660307/8354160326';

  // Google'ın resmi test kimlikleri: debug modda kendi reklamlarına tıklayıp hesabını riske atma.
  static const _testAndroidBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const _testIosBanner = 'ca-app-pub-3940256099942544/2934735716';
  static const _testAndroidRewarded = 'ca-app-pub-3940256099942544/5354046379';
  static const _testIosRewarded = 'ca-app-pub-3940256099942544/6978759866';

  static bool get isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get bannerId => kDebugMode ? (isIos ? _testIosBanner : _testAndroidBanner) : (isIos ? _iosBanner : _androidBanner);
  static String get rewardedId => kDebugMode ? (isIos ? _testIosRewarded : _testAndroidRewarded) : (isIos ? _iosRewarded : _androidRewarded);

  // ── Yasal bağlantılar (mağazalar abonelikte ister) ──────────
  /// Kendi gizlilik politikası adresini buraya yaz.
  static const privacyUrl = 'https://grkmcomert.github.io/rythmo/privacy.html';

  /// Atlas içeriğini gözden geçiren hekim ya da sağlık çalışanı (ör. 'Uzm. Dr. Ad Soyad, Aralık 2026').
  /// Boşsa atlasta hiçbir gözden geçirme iddiası gösterilmez. Yalnızca gerçekten bir inceleme yapıldıysa doldur.
  static const clinicalReview = '';

  /// Apple'ın standart kullanım koşulları (kendi koşulların yoksa bu yeterli).
  static const termsUrl = 'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/';
}
