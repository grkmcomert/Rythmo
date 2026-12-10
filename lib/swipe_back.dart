import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// iOS'ta geri dönmek için iPhone'daki gibi ekranın sol kenarından sağa kaydırılır (Flutter'ın Cupertino geçişi).
/// Çıkışı onaya bağlayan ekranlarda (ders) Flutter kenar kaydırmasını kapatır; burada aynı kenar
/// hareketi "çıkılsın mı?" sorusunu açar, böylece kaydırma hiçbir ekranda boşa gitmez.
class SwipeBackTransitionsBuilder extends PageTransitionsBuilder {
  const SwipeBackTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return CupertinoRouteTransitionMixin.buildPageTransitions<T>(
      route,
      context,
      animation,
      secondaryAnimation,
      route.fullscreenDialog ? child : _AskOnEdgeSwipe<T>(route: route, child: child),
    );
  }
}

/// Uygulamanın teması: iOS'ta kenardan geri kaydırma, diğer platformlarda Flutter'ın varsayılanı.
PageTransitionsTheme buildPageTransitions() => PageTransitionsTheme(builders: {
      ...const PageTransitionsTheme().builders,
      TargetPlatform.iOS: const SwipeBackTransitionsBuilder(),
    });

/// Cupertino ile aynı kenar genişliği.
const double _kEdge = 20;
const double _kMinFlingVelocity = 1.0; // Saniyede ekran genişliği.

class _AskOnEdgeSwipe<T> extends StatefulWidget {
  const _AskOnEdgeSwipe({super.key, required this.route, required this.child});
  final PageRoute<T> route;
  final Widget child;

  @override
  State<_AskOnEdgeSwipe<T>> createState() => _AskOnEdgeSwipeState<T>();
}

class _AskOnEdgeSwipeState<T> extends State<_AskOnEdgeSwipe<T>> {
  late final HorizontalDragGestureRecognizer _drag = HorizontalDragGestureRecognizer(debugOwner: this)
    ..onStart = _start
    ..onUpdate = _update
    ..onEnd = _end;

  double _dx = 0;

  PageRoute<T> get _route => widget.route;

  /// Yalnızca Flutter'ın kendi kenar kaydırması kapalıyken (onaylı çıkış) devreye girer.
  bool get _wanted =>
      _route.isCurrent && !_route.isFirst && !_route.popGestureEnabled && !(_route.navigator?.userGestureInProgress ?? true);

  double _logical(double v) => Directionality.of(context) == TextDirection.rtl ? -v : v;

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  void _start(DragStartDetails d) => _dx = 0;

  void _update(DragUpdateDetails d) => _dx += _logical(d.primaryDelta ?? 0);

  void _end(DragEndDetails d) {
    final width = context.size!.width;
    final velocity = _logical(d.velocity.pixelsPerSecond.dx) / width;
    if (_dx > width * 0.25 || velocity > _kMinFlingVelocity) _route.navigator?.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final notch = Directionality.of(context) == TextDirection.rtl ? MediaQuery.paddingOf(context).right : MediaQuery.paddingOf(context).left;
    return Stack(fit: StackFit.passthrough, children: [
      widget.child,
      PositionedDirectional(
        start: 0,
        width: max(notch, _kEdge),
        top: 0,
        bottom: 0,
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (e) {
            if (_wanted) _drag.addPointer(e);
          },
        ),
      ),
    ]);
  }
}
