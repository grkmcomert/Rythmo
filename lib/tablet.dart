import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme.dart';

/// iPad ve diğer tabletler: ekranlar telefon için tasarlandı. Geniş ekranda uygulama ortada bir sütunda
/// çizilir ve okunur kalsın diye büyütülür (en çok 1,3 kat). Dokunma, klavye ve güvenli alan
/// ölçüleri sütuna göre çevrilir. Yatay tutuşta ve bölünmüş ekranda da çalışır; dar pencerede
/// (kısa kenar < 600) telefon düzenine döner.
class TabletFrame extends StatelessWidget {
  const TabletFrame({super.key, required this.child});
  final Widget child;

  /// Kısa kenarı bu kadar (mantıksal piksel) ve üstü olan pencere tablet sayılır.
  static const minShortestSide = 600.0;

  /// Sütunun büyütülmeden önceki en fazla genişliği (büyük telefon genişliği).
  static const columnWidth = 580.0;

  /// Büyütmeden sonra sütunda en az kalacak yükseklik; kısa (yatay) ekranda büyütme azalır.
  static const minLayoutHeight = 760.0;

  static const maxScale = 1.3;

  static bool isTablet(Size size) => size.shortestSide >= minShortestSide;

  /// Pencere boyutuna göre büyütme oranı ve sütunun mantıksal boyutu.
  static (double, Size) layoutFor(Size size) {
    final scale = (size.height / minLayoutHeight).clamp(1.0, maxScale).toDouble();
    return (scale, Size(math.min(size.width / scale, columnWidth), size.height / scale));
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (!isTablet(media.size)) return child;
    final (scale, inner) = layoutFor(media.size);
    EdgeInsets down(EdgeInsets e) => EdgeInsets.fromLTRB(e.left / scale, e.top / scale, e.right / scale, e.bottom / scale);
    return ColoredBox(
      color: C.bg,
      child: Center(
        child: DecoratedBox(
          decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x142D2640), blurRadius: 40)]),
          child: SizedBox(
            width: inner.width * scale,
            height: media.size.height,
            child: ClipRect(
              child: FittedBox(
                fit: BoxFit.fill,
                child: SizedBox.fromSize(
                  size: inner,
                  child: MediaQuery(
                    data: media.copyWith(
                      size: inner,
                      // Sütun ekranın yanlarına değmez: sol/sağ güvenli alan payı sütuna taşınmaz.
                      padding: down(media.padding).copyWith(left: 0, right: 0),
                      viewPadding: down(media.viewPadding).copyWith(left: 0, right: 0),
                      viewInsets: down(media.viewInsets),
                      systemGestureInsets: down(media.systemGestureInsets),
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
