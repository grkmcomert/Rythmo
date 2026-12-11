import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'l10n.dart';
import 'theme.dart';

/// "EKG aslında nedir?" dersinin canlı çizimi: gerçekçi bir kalp kesiti ve altında onunla aynı anda akan EKG.
///
/// Kalp, Flow'da üretilmiş dört odacıklı kesit görselidir (assets/images/lesson/heart_real.png). Görsel bir ağ
/// (mesh) üzerinde bükülür: atriyumlar P'den sonra sıkışır, QRS'ten hemen sonra AV düzlemi apekse iner ve ventrikül
/// duvarları kalınlaşır, T'nin sonunda kalp gevşer. Odacıkları ve damarları gerçek kan dokusu (blood.jpg) doldurur;
/// kan kapaklardan jet olarak geçer, odacık küçüldükçe kanı da küçülür. Kapak yaprakçıkları ve kordalar ayrı
/// katmandadır (heart_valves.png), kanın üstünde kalır ve kapanırken kalkar. Elektrik (sarı ışık), kasılma, kapaklar
/// ve kan akışı tek bir zaman çizelgesine bağlıdır; şeritteki her bölüm kalpte o anda olanla eşleşir.
///
/// Sahneler: 'path' (odacıklar ve kanın yolu), 'wiring' (elektrik yolu), 'p', 'pr', 'qrs', 'st', 't', 'cycle'.
class HeartCycle extends StatefulWidget {
  const HeartCycle({super.key, required this.scene, this.debugAt});
  final String scene;

  /// Yalnızca ön izleme için: animasyonu bu anda (0-1) durdurur.
  final double? debugAt;

  @override
  State<HeartCycle> createState() => _HeartCycleState();
}

// ─────────────────────────── Zaman çizelgesi (bir atım = 0-1, 60/dk) ───────────────────────────

class _Phase {
  const _Phase(this.id, this.start, this.end, this.color);
  final String id;
  final double start, end;
  final Color color;

  /// Şeritte görünen ad (P, PR, QRS…). Kimlik küçük harf: sahne adlarıyla aynı.
  String get label => id.toUpperCase();
  bool has(double ct) => ct >= start && ct < end;
}

const _phases = <_Phase>[
  _Phase('p', 0, .10, Color(0xFF59B8FF)),
  _Phase('pr', .10, .165, Color(0xFFB08CFF)),
  _Phase('qrs', .165, .235, Color(0xFFFF5577)),
  _Phase('st', .235, .34, Color(0xFFFF9A3C)),
  _Phase('t', .34, .53, Color(0xFFFFD34D)),
  _Phase('tp', .53, 1.0, Color(0xFF9AA8BE)),
];

_Phase _phaseAt(double ct) => _phases.firstWhere((p) => p.has(ct), orElse: () => _phases.last);

_Phase? _phaseById(String id) {
  for (final p in _phases) {
    if (p.id == id) return p;
  }
  return null;
}

const _electric = Color(0xFFFFEC6E);
const _recharge = Color(0xFF7DF3FF);
const _venousSwatch = Color(0xFF6B2350);
const _arterialSwatch = Color(0xFFD7262F);

double _clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);
double _ramp(double x, double a, double b) => _clamp01((x - a) / (b - a));
double _smooth(double x) {
  final c = _clamp01(x);
  return c * c * (3 - 2 * c);
}

double _easeOut(double x) {
  final c = _clamp01(x);
  return 1 - (1 - c) * (1 - c);
}

/// a'da başlayıp tepe'de 1 olan, b'de biten yumuşak tümsek.
double _bell(double x, double a, double peak, double b) {
  if (x <= a || x >= b) return 0;
  return x < peak ? _smooth((x - a) / (peak - a)) : _smooth((b - x) / (b - peak));
}

double _g(double x, double mu, double s) => exp(-(x - mu) * (x - mu) / (2 * s * s));

double _beat(double x) =>
    .15 * _g(x, .05, .022) -
    .12 * _g(x, .172, .007) +
    1.0 * _g(x, .195, .009) -
    .28 * _g(x, .218, .008) +
    .32 * (x < .44 ? _g(x, .44, .045) : _g(x, .44, .03));

/// Derivasyon II benzeri tek atım (mV). [ct] atım içindeki an (0-1).
double ecgAt(double ct) {
  final x = ct - ct.floorToDouble();
  return _beat(x) + _beat(x - 1) + _beat(x + 1);
}

// Elektrik
double _atrialFront(double ct) => _smooth(_ramp(ct, 0, .09));
double _atrialCharge(double ct) => ct < .17 ? 1 : 1 - _ramp(ct, .17, .26);
double _ventFront(double ct) => _smooth(_ramp(ct, .165, .235));
double _ventRepol(double ct) => _ramp(ct, .36, .53);

// Mekanik (Wiggers diyagramına göre; elektrikten 40-60 ms sonra gelir).
const _atrialOn = .06, _atrialOff = .21;
const _ventOn = .205, _ventOff = .495;

double _atrialSqueeze(double ct) => _bell(ct, _atrialOn, .135, _atrialOff);

/// Ventrikül kasılması: eş hacimli kasılma, atım (en hızlı başta), eş hacimli gevşeme, hızlı dolum.
/// Atriyum kasılması sırasında hafif eksidir: ventrikül biraz daha dolar ve genişler.
double _ventSqueeze(double ct) {
  if (ct < _ventOn) return -.10 * _bell(ct, .07, .15, _ventOn);
  if (ct < .265) return .10 * _smooth((ct - _ventOn) / (.265 - _ventOn));
  if (ct < _ventOff) return .10 + .90 * _easeOut((ct - .265) / (_ventOff - .265));
  if (ct < .555) return 1 - .04 * (ct - _ventOff) / (.555 - _ventOff);
  if (ct < .74) return .96 * (1 - _easeOut((ct - .555) / .185));
  return 0;
}

/// Triküspit ve mitral kapak: QRS'in sonunda kapanır, T'den sonra açılır.
double _avOpen(double ct) {
  if (ct < .205) return 1;
  if (ct < .225) return 1 - _ramp(ct, .205, .225);
  if (ct < .555) return 0;
  if (ct < .575) return _ramp(ct, .555, .575);
  return 1;
}

/// Pulmoner ve aort kapağı: ST boyunca açık, T'nin sonunda kapanır.
double _slOpen(double ct) {
  if (ct < .265 || ct > .495) return 0;
  if (ct < .285) return _ramp(ct, .265, .285);
  if (ct < .475) return 1;
  return 1 - _ramp(ct, .475, .495);
}

/// Atriyumlardan ventriküllere akış: hızlı dolum (E), yavaş dolum, atriyum kasılması (A).
double _avFlow(double ct) {
  final open = _avOpen(ct);
  if (open == 0) return 0;
  final e = _bell(ct, .555, .615, .75);
  final slow = ct >= .7 || ct < .06 ? .14 : 0.0;
  final a = .85 * _bell(ct, .065, .14, .21);
  return open * min(1, e + slow + a);
}

/// Ventriküllerden aort ve pulmoner artere atılan kan: atımın başında en hızlı.
double _ejection(double ct) => _slOpen(ct) * _bell(ct, .265, .32, .495);

/// Vena kava ve pulmoner venlerden atriyumlara dönen kan. Ventrikül kasılırken AV düzlemi aşağı iner ve
/// atriyumlar kanı çeker; atriyum kasılırken dönüş kısa bir an yavaşlar.
double _venousReturn(double ct) =>
    max(0, .35 + .45 * _bell(ct, .265, .42, .555) + .3 * _bell(ct, .555, .61, .72) - .3 * _atrialSqueeze(ct));

// ─────────────────────────── Geometri (görselde 0-100 birim) ───────────────────────────

/// Ekranda görünen bölge.
const _view = Rect.fromLTRB(5, 1, 96, 97);

const _sa = Offset(27.8, 38.0);
const _avNode = Offset(41.2, 59.0);
const _hisEnd = Offset(51.4, 59.0);
const _ventOrigin = Offset(58.0, 68.0);

/// AV düzlemine dik, tabandan apekse doğru birim vektör ve apeks.
const _down = Offset(.267, .963);
const _apex = Offset(62.0, 93.5);
const _axisLen = 40.0;
const _descent = 5.2;

class _Mech {
  _Mech(double ct)
      : a = _atrialSqueeze(ct),
        v = _ventSqueeze(ct),
        ej = _ejection(ct),
        avClosed = 1 - _avOpen(ct),
        sl = _slOpen(ct);
  final double a, v, ej, avClosed, sl;
}

/// Odacık ya da damar için elips: [rot] derece; u ekseni kısa, w ekseni uzun eksen.
class _Ell {
  const _Ell(this.c, this.rx, this.ry, this.rot, this.wall);
  final Offset c;
  final double rx, ry, rot, wall;
}

const _raE = _Ell(Offset(32.2, 50.5), 8.2, 11.5, 0, .35);
const _laE = _Ell(Offset(65.8, 43.8), 8.4, 8.6, 0, .35);
const _lvE = _Ell(Offset(66.8, 70.0), 7.6, 15.5, -15.5, .6);
const _rvE = _Ell(Offset(41.0, 73.0), 9.5, 11.5, -25, .35);
const _aoE = _Ell(Offset(46.5, 27.0), 6.5, 12.0, 0, .5);
const _paE = _Ell(Offset(61.0, 28.5), 12.0, 4.8, -12, .5);

/// Elipsin içindeki noktalar merkeze doğru orantılı kayar; dışarıda etki duvar kalınlığı boyunca azalır.
/// Böylece boşluk küçülürken duvar kalınlaşır (gerçek kasılma gibi).
Offset _pinch(Offset p, _Ell e, double ks, double kl) {
  if (ks == 0 && kl == 0) return Offset.zero;
  final r = e.rot * pi / 180;
  final cs = cos(r), sn = sin(r);
  final dx = p.dx - e.c.dx, dy = p.dy - e.c.dy;
  final u = dx * cs + dy * sn;
  final w = -dx * sn + dy * cs;
  final rho = sqrt((u / e.rx) * (u / e.rx) + (w / e.ry) * (w / e.ry));
  double h;
  if (rho <= 1) {
    h = 1;
  } else {
    final x = (rho - 1) / e.wall;
    if (x > 3) return Offset.zero;
    h = exp(-x * x) / rho;
  }
  final du = -ks * u * h, dw = -kl * w * h;
  return Offset(du * cs - dw * sn, du * sn + dw * cs);
}

/// Dokunun o andaki yer değiştirmesi.
Offset _disp(Offset p, _Mech m) {
  var dx = 0.0, dy = 0.0;
  if (m.v != 0) {
    // Taban (AV düzlemi) apekse iner; apeks neredeyse yerinde kalır, atriyumlar aşağı doğru gerilir.
    final qx = p.dx - _apex.dx, qy = p.dy - _apex.dy;
    final h = -(qx * _down.dx + qy * _down.dy) / _axisLen;
    final f = h <= 0 ? 0.0 : (h <= 1 ? h : 1 - _smooth((h - 1) / .85));
    dx += _down.dx * _descent * m.v * f;
    dy += _down.dy * _descent * m.v * f;
    final lv = _pinch(p, _lvE, .30 * m.v, .05 * m.v), rv = _pinch(p, _rvE, .24 * m.v, .07 * m.v);
    dx += lv.dx + rv.dx;
    dy += lv.dy + rv.dy;
  }
  if (m.a != 0) {
    final ra = _pinch(p, _raE, .14 * m.a, .14 * m.a), la = _pinch(p, _laE, .14 * m.a, .14 * m.a);
    dx += ra.dx + la.dx;
    dy += ra.dy + la.dy;
  }
  if (m.ej > 0) {
    // Atılan kan aortu ve pulmoner gövdeyi biraz genişletir.
    final ao = _pinch(p, _aoE, -.05 * m.ej, -.03 * m.ej), pa = _pinch(p, _paE, 0, -.09 * m.ej);
    dx += ao.dx + pa.dx;
    dy += ao.dy + pa.dy;
  }
  return Offset(dx, dy);
}

/// Triküspit ve mitral: kapanırken yaprakçık uçları anulusa doğru kalkar ve ortada birleşir, kordalar gerilir.
Offset _leaflet(Offset p, Offset c, Offset along, double halfW, double tipN, double endN, double k, double lift) {
  final nrm = Offset(-along.dy, along.dx);
  final qx = p.dx - c.dx, qy = p.dy - c.dy;
  final s = qx * along.dx + qy * along.dy;
  final n = qx * nrm.dx + qy * nrm.dy;
  if (n <= -1 || n >= endN || s.abs() > halfW + 3) return Offset.zero;
  final wn = n < tipN ? _smooth((n + 1) / (tipN + 1)) : 1 - _smooth((n - tipN) / (endN - tipN));
  final ws = 1 - _smooth((s.abs() - halfW) / 3);
  final w = wn * ws * k;
  return along * (-s * .3 * w) + nrm * (-lift * w);
}

/// Pulmoner ve aort kapakçıkları: açılırken duvarlara doğru itilir.
Offset _cusps(Offset p, Offset c, Offset across, double halfW, double halfH, double k, double push) {
  final up = Offset(across.dy, -across.dx);
  final qx = p.dx - c.dx, qy = p.dy - c.dy;
  final s = qx * across.dx + qy * across.dy;
  final u = qx * up.dx + qy * up.dy;
  if (s.abs() > halfW + 2 || u.abs() > halfH + 2) return Offset.zero;
  final wv = 1 - _smooth((u.abs() - halfH) / 2);
  final ws = 1 - _smooth((s.abs() - halfW) / 2);
  final t = s / 1.4;
  final tanhS = (exp(t) - exp(-t)) / (exp(t) + exp(-t));
  return across * (tanhS * push * k * wv * ws * (1 - _clamp01(s.abs() / halfW) * .6)) + up * (.8 * k * wv * ws);
}

Offset _valveDisp(Offset p, _Mech m) {
  var d = Offset.zero;
  if (m.avClosed > 0) {
    d += _leaflet(p, const Offset(66.8, 52.8), const Offset(1, 0), 7.2, 5.8, 16.5, m.avClosed, 3.4);
    d += _leaflet(p, const Offset(35.0, 61.6), const Offset(.952, -.305), 7.4, 5.2, 15.0, m.avClosed, 3.0);
  }
  if (m.sl > 0) {
    d += _cusps(p, const Offset(48.3, 48.6), const Offset(1, 0), 4.6, 3.0, m.sl, 1.6);
    d += _cusps(p, const Offset(56.8, 52.4), const Offset(.6, .8), 2.6, 3.6, m.sl, .9);
  }
  return d;
}

// ─── Ağ (mesh) ───

const _gridN = 50;

final List<Offset> _gridPts = [
  for (var j = 0; j <= _gridN; j++)
    for (var i = 0; i <= _gridN; i++) Offset(i * 100 / _gridN, j * 100 / _gridN),
];

final Uint16List _gridIdx = () {
  final out = <int>[];
  const w = _gridN + 1;
  for (var j = 0; j < _gridN; j++) {
    for (var i = 0; i < _gridN; i++) {
      final a = j * w + i, b = a + 1, c = a + w, d = c + 1;
      out.addAll([a, b, c, b, d, c]);
    }
  }
  return Uint16List.fromList(out);
}();

final Map<int, Float32List> _texCache = {};
Float32List _texFor(int width) => _texCache.putIfAbsent(width, () {
      final k = width / 100;
      final out = Float32List(_gridPts.length * 2);
      for (var i = 0; i < _gridPts.length; i++) {
        out[i * 2] = _gridPts[i].dx * k;
        out[i * 2 + 1] = _gridPts[i].dy * k;
      }
      return out;
    });

// ─── Kan bölgeleri ───

/// Kanın bulunduğu bölge: odacık boşluğu ya da damar lümeni. [flow] o anki akış yönü ve hızı (birim / atım).
class _Blood {
  const _Blood(this.id, this.outline, this.arterial, this.flow, {this.vessel = false});
  final String id;
  final List<Offset> outline;
  final bool arterial, vessel;
  final (Offset, double) Function(double ct) flow;
}

Offset _dir(double x, double y) {
  final l = sqrt(x * x + y * y);
  return Offset(x / l, y / l);
}

/// Merkez çizgisi ve yarı genişliklerden tüp çokgeni.
List<Offset> _tube(List<Offset> c, List<double> hw) {
  final left = <Offset>[], right = <Offset>[];
  for (var i = 0; i < c.length; i++) {
    final a = c[max(0, i - 1)], b = c[min(c.length - 1, i + 1)];
    final t = _dir(b.dx - a.dx, b.dy - a.dy);
    final n = Offset(-t.dy, t.dx);
    final w = hw[min(i, hw.length - 1)];
    left.add(c[i] + n * w);
    right.add(c[i] - n * w);
  }
  return [...left, ...right.reversed];
}

const _raPts = [
  Offset(28.4, 40.0), Offset(31.0, 38.9), Offset(34.0, 38.9), Offset(36.8, 39.8), Offset(38.8, 41.8), Offset(39.8, 44.5),
  Offset(40.2, 48.0), Offset(40.2, 52.0), Offset(39.9, 56.0), Offset(39.3, 59.0), Offset(36.0, 60.6), Offset(32.5, 61.6),
  Offset(29.2, 62.6), Offset(27.0, 60.0), Offset(25.6, 57.5), Offset(24.6, 54.5), Offset(24.2, 51.0), Offset(24.3, 47.5),
  Offset(25.0, 44.0), Offset(26.4, 41.5),
];

const _rvPts = [
  Offset(42.2, 45.0), Offset(43.6, 42.8), Offset(49.0, 42.0), Offset(54.0, 42.6), Offset(55.2, 44.8), Offset(54.9, 48.5),
  Offset(53.6, 52.5), Offset(51.4, 56.5), Offset(50.0, 59.5), Offset(50.5, 63.0), Offset(51.8, 67.5), Offset(53.2, 72.0),
  Offset(54.8, 77.0), Offset(56.5, 82.0), Offset(58.2, 86.3), Offset(55.0, 88.0), Offset(50.0, 87.0), Offset(45.0, 85.6),
  Offset(40.0, 83.3), Offset(36.0, 80.0), Offset(33.0, 76.0), Offset(31.0, 72.0), Offset(29.8, 68.0), Offset(29.2, 64.2),
  Offset(32.5, 62.6), Offset(36.2, 61.4), Offset(39.6, 60.1), Offset(41.6, 58.0), Offset(42.1, 52.0),
];

const _laPts = [
  Offset(58.6, 38.0), Offset(61.0, 35.8), Offset(64.5, 34.9), Offset(68.5, 35.4), Offset(71.5, 37.3), Offset(73.6, 40.5),
  Offset(74.3, 44.5), Offset(73.8, 48.5), Offset(72.6, 51.6), Offset(69.0, 52.6), Offset(63.0, 52.8), Offset(59.6, 52.1),
  Offset(57.7, 49.0), Offset(57.2, 45.0), Offset(57.6, 41.0),
];

const _lvPts = [
  Offset(55.4, 45.5), Offset(56.3, 44.2), Offset(57.1, 45.2), Offset(57.3, 48.5), Offset(58.2, 51.2), Offset(59.8, 52.7),
  Offset(63.0, 53.0), Offset(69.0, 52.9), Offset(73.6, 53.1), Offset(75.4, 56.5), Offset(76.2, 62.0), Offset(76.3, 68.0),
  Offset(75.8, 73.5), Offset(74.4, 78.5), Offset(72.2, 83.0), Offset(69.0, 86.3), Offset(66.0, 85.3), Offset(63.8, 81.0),
  Offset(62.0, 76.0), Offset(60.2, 71.0), Offset(58.6, 66.0), Offset(57.2, 61.0), Offset(56.2, 57.0), Offset(55.6, 52.0),
  Offset(55.3, 48.0),
];

const _svcLine = [Offset(33.7, 17.6), Offset(33.4, 27.0), Offset(33.2, 36.4)];
const _ivcLine = [Offset(31.0, 90.6), Offset(30.9, 84.0), Offset(30.8, 78.4)];
const _paLine = [
  Offset(49.5, 42.3), Offset(51.0, 36.5), Offset(54.5, 31.5), Offset(60.0, 28.3), Offset(66.0, 27.0), Offset(71.5, 26.3),
  Offset(74.8, 26.2),
];
const _aoLine = [
  Offset(46.0, 41.0), Offset(45.5, 32.0), Offset(46.0, 24.0), Offset(48.5, 17.5), Offset(54.0, 13.6), Offset(60.0, 14.6),
  Offset(63.5, 19.0), Offset(64.6, 24.5),
];

final List<_Blood> _bloods = [
  _Blood('svc', _tube(_svcLine, [4.0, 4.6, 5.0]), false, (ct) => (const Offset(0, 1), 26 * _venousReturn(ct)), vessel: true),
  _Blood('ivc', _tube(_ivcLine, [4.5]), false, (ct) => (const Offset(0, -1), 26 * _venousReturn(ct)), vessel: true),
  _Blood('pvR1', _tube(const [Offset(73.6, 37.4), Offset(77.4, 35.0), Offset(80.4, 33.5)], [2.3]), true,
      (ct) => (_dir(-.85, .5), 26 * _venousReturn(ct)), vessel: true),
  _Blood('pvR2', _tube(const [Offset(74.0, 42.6), Offset(78.0, 41.7), Offset(81.2, 41.2)], [2.3]), true,
      (ct) => (_dir(-1, .2), 26 * _venousReturn(ct)), vessel: true),
  _Blood('pvL1', _tube(const [Offset(24.0, 38.8), Offset(20.5, 38.3), Offset(17.6, 38.4)], [2.0]), true,
      (ct) => (const Offset(1, 0), 26 * _venousReturn(ct)), vessel: true),
  _Blood('pvL2', _tube(const [Offset(23.6, 45.2), Offset(20.4, 45.6), Offset(17.4, 46.2)], [2.0]), true,
      (ct) => (const Offset(1, 0), 26 * _venousReturn(ct)), vessel: true),
  _Blood('ao', _tube(_aoLine, [6.0, 6.2, 6.2, 6.0, 5.8, 5.5, 5.0, 4.6]), true, (ct) => (_dir(.1, -1), 5 + 70 * _ejection(ct)),
      vessel: true),
  _Blood('br1', _tube(const [Offset(44.6, 14.5), Offset(43.3, 8.5), Offset(42.9, 4.8)], [2.4]), true,
      (ct) => (const Offset(0, -1), 5 + 60 * _ejection(ct)), vessel: true),
  _Blood('br2', _tube(const [Offset(53.5, 12.0), Offset(53.4, 7.0), Offset(53.5, 4.2)], [1.9]), true,
      (ct) => (const Offset(0, -1), 5 + 60 * _ejection(ct)), vessel: true),
  _Blood('br3', _tube(const [Offset(59.0, 13.0), Offset(60.0, 8.5), Offset(60.8, 5.4)], [2.0]), true,
      (ct) => (const Offset(0, -1), 5 + 60 * _ejection(ct)), vessel: true),
  _Blood('pa', _tube(_paLine, [6.2, 5.6, 5.0, 4.7, 4.6, 4.5, 4.5]), false, (ct) => (_dir(.84, -.54), 4 + 70 * _ejection(ct)),
      vessel: true),
  _Blood('ra', _raPts, false, (ct) => (_dir(.22, .97), 4 + 16 * _venousReturn(ct) + 34 * _avFlow(ct))),
  _Blood('la', _laPts, true, (ct) => (_dir(-.1, 1), 4 + 16 * _venousReturn(ct) + 34 * _avFlow(ct))),
  _Blood('rv', _rvPts, false, (ct) {
    final ej = _ejection(ct), fill = _avFlow(ct);
    return ej > fill ? (_dir(.21, -.98), 4 + 55 * ej) : (_dir(.27, .96), 4 + 34 * fill);
  }),
  _Blood('lv', _lvPts, true, (ct) {
    final ej = _ejection(ct), fill = _avFlow(ct);
    return ej > fill ? (_dir(-.37, -.93), 4 + 55 * ej) : (_dir(.04, 1), 4 + 34 * fill);
  }),
];

/// Kalp kası bölgeleri (elektrik ışığı yalnızca buralarda, görselin opak piksellerinde yanar).
const _atrialMuscle = [
  [
    Offset(19.8, 50.0), Offset(20.5, 44.5), Offset(23.0, 40.0), Offset(27.5, 37.0), Offset(33.5, 36.3), Offset(38.5, 37.2),
    Offset(41.5, 40.5), Offset(42.3, 46.0), Offset(42.2, 54.0), Offset(41.5, 59.5), Offset(36.0, 61.5), Offset(29.0, 63.5),
    Offset(24.0, 64.0), Offset(21.0, 60.0), Offset(19.8, 55.0),
  ],
  [
    Offset(56.4, 46.0), Offset(56.5, 39.5), Offset(59.5, 35.0), Offset(64.5, 33.3), Offset(70.0, 33.8), Offset(74.5, 37.0),
    Offset(76.5, 42.0), Offset(76.8, 48.0), Offset(75.0, 52.3), Offset(74.0, 53.5), Offset(66.0, 53.5), Offset(60.0, 53.3),
    Offset(57.5, 51.0),
  ],
];

const _ventMuscle = [
  Offset(21.0, 62.0), Offset(24.0, 64.2), Offset(29.0, 63.8), Offset(36.0, 61.8), Offset(41.5, 59.8), Offset(42.0, 55.0),
  Offset(42.3, 46.0), Offset(44.0, 42.5), Offset(50.0, 41.5), Offset(55.5, 43.0), Offset(56.5, 50.0), Offset(60.0, 53.5),
  Offset(74.0, 53.5), Offset(75.5, 52.0), Offset(77.5, 50.0), Offset(80.0, 53.0), Offset(82.5, 60.0), Offset(83.5, 68.0),
  Offset(83.0, 76.0), Offset(80.5, 83.0), Offset(76.0, 89.0), Offset(70.0, 93.0), Offset(62.0, 95.0), Offset(52.0, 94.5),
  Offset(44.0, 92.5), Offset(37.0, 89.0), Offset(31.0, 84.0), Offset(26.0, 77.0), Offset(22.5, 70.0), Offset(21.0, 65.0),
];

/// İleti sisteminin bir parçası: sinyal [t0]-[t1] arasında ilerler. [width] hattın kalınlığı (uca doğru incelir),
/// [twig] kasın içine giden kısa Purkinje dalı.
class _Wire {
  const _Wire(this.pts, this.t0, this.t1, {this.width = .9, this.twig = false});
  final List<Offset> pts;
  final double t0, t1, width;
  final bool twig;
}

/// Atriyumlarda ayrı bir kablo yok: sinyal kasın içinde dalga gibi yayılır (bkz. [_HeartPainter._electricity]).
/// Ventriküllerde His demeti septumun tepesinden iner, iki dala ayrılır; Purkinje lifleri apeksten duvarların
/// iç yüzüne yayılır.
const _hisWire = _Wire([_avNode, Offset(46.3, 59.3), _hisEnd], .15, .165, width: 1.0);
// Sağ dal septumun sağ ventrikül yüzünde, sol dal sol ventrikül yüzünde iner.
const _rightBranch = _Wire([_hisEnd, Offset(52.2, 64.5), Offset(54.0, 71.5), Offset(56.0, 79.0), Offset(57.6, 86.0)], .165, .195, width: .8);
const _leftBranch =
    _Wire([_hisEnd, Offset(55.0, 61.6), Offset(57.6, 66.5), Offset(59.4, 72.0), Offset(61.4, 78.5), Offset(63.6, 85.4)], .165, .195, width: .8);
// Purkinje lifleri apeksten ventriküllerin alt ve dış duvarına yayılır.
const _rightPurkinje = _Wire([
  Offset(57.6, 86.0), Offset(55.0, 89.2), Offset(50.0, 89.6), Offset(45.0, 88.4), Offset(40.4, 86.0), Offset(36.4, 82.6),
  Offset(33.4, 78.6), Offset(31.6, 74.6),
], .195, .232, width: .6);
const _leftPurkinje = _Wire([
  Offset(63.6, 85.4), Offset(66.4, 89.0), Offset(70.2, 89.2), Offset(73.8, 86.8), Offset(76.6, 82.6), Offset(78.3, 77.2),
  Offset(79.0, 71.4), Offset(79.0, 66.0),
], .195, .232, width: .6);

/// Bir hattan kasın içine (boşluğun tersine) eğik çıkan ince lifler: ağaç dalı gibi, ilerleme yönüne doğru.
List<_Wire> _twigs(_Wire main, Offset cavity, List<double> at) {
  final pts = main.pts;
  final len = <double>[0];
  for (var i = 1; i < pts.length; i++) {
    len.add(len.last + (pts[i] - pts[i - 1]).distance);
  }
  final out = <_Wire>[];
  for (final u in at) {
    final d = u * len.last;
    var i = 1;
    while (i < pts.length - 1 && len[i] < d) {
      i++;
    }
    final k = (d - len[i - 1]) / max(len[i] - len[i - 1], 1e-6);
    final p = Offset.lerp(pts[i - 1], pts[i], k)!;
    final tv = pts[i] - pts[i - 1];
    final t = tv / max(tv.distance, 1e-6);
    var n = Offset(-t.dy, t.dx);
    if ((p - cavity).dx * n.dx + (p - cavity).dy * n.dy < 0) n = -n;
    for (final (side, size) in [(n, 2.4), (n * .35, 1.6)]) {
      final dir = t * .75 + side;
      final end = p + dir / dir.distance * size;
      final t0 = main.t0 + (main.t1 - main.t0) * u;
      out.add(_Wire([p, end], t0, t0 + .012, width: .4, twig: true));
    }
  }
  return out;
}

final List<_Wire> _wires = [
  _hisWire,
  _rightBranch,
  _leftBranch,
  _rightPurkinje,
  _leftPurkinje,
  ..._twigs(_rightPurkinje, const Offset(43.0, 72.0), const [.22, .48, .74]),
  ..._twigs(_leftPurkinje, const Offset(67.0, 70.0), const [.2, .46, .72]),
];

// ─────────────────────────── Yazı önbelleği ───────────────────────────

/// Çizimdeki yazılar her karede yeniden dizilirse (özellikle web'de) animasyon takılır; bir kez dizilip saklanır.
/// Yazı tipi sonradan yüklenirse önbellek boşaltılır.
final _texts = <String, TextPainter>{};

TextPainter _cachedText(String key, TextPainter Function() build) {
  if (_texts.length > 400) _texts.clear();
  return _texts.putIfAbsent(key, build);
}

// ─────────────────────────── Bileşen ───────────────────────────

class _HeartCycleState extends State<HeartCycle> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  late double _ct = _startAt;
  bool _playing = true;
  bool _slow = false;
  bool _started = false;
  double _time = 0;

  /// Her kan bölgesinin doku kayması (akış yönünde biriken yol).
  final _flowOff = List<Offset>.generate(_bloods.length, (i) => Offset(i * 7.3, i * 3.1));

  final _images = <String, ui.Image>{};
  final _streams = <(ImageStream, ImageStreamListener)>[];

  _Phase? get _focus => _phaseById(widget.scene);

  double get _startAt => switch (widget.scene) {
        'path' => .56,
        'wiring' => .9,
        'cycle' => .9,
        _ => max(0, (_focus?.start ?? .9) - .06) % 1,
      };

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_fontsChanged);
  }

  void _fontsChanged() {
    _texts.clear();
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    for (final name in ['heart_real.png', 'heart_valves.png', 'blood.jpg']) {
      final stream = AssetImage('assets/images/lesson/$name').resolve(createLocalImageConfiguration(context));
      final listener = ImageStreamListener((info, _) {
        if (mounted) setState(() => _images[name] = info.image);
      });
      stream.addListener(listener);
      _streams.add((stream, listener));
    }
    final at = widget.debugAt;
    if (at != null) {
      _playing = false;
      _ct = at;
      // Ön izleme karelerinin art arda oynatılabilmesi için akış hep atımın başından birikir.
      _time = at * 4.5;
      _advanceFlow(0, at);
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _playing = false;
      final f = _focus;
      _ct = f == null ? .3 : (f.start + f.end) / 2;
    } else {
      _ticker.start();
    }
  }

  /// Kan dokusunu [from]-[to] arasındaki akışla kaydırır.
  void _advanceFlow(double from, double to) {
    const steps = 40;
    final dct = (to - from) / steps;
    for (var s = 0; s < steps; s++) {
      final ct = (from + dct * (s + .5)) % 1;
      for (var i = 0; i < _bloods.length; i++) {
        final (dir, speed) = _bloods[i].flow(ct);
        _flowOff[i] += dir * (speed * dct);
      }
    }
  }

  /// Bir atımın ekranda sürdüğü saniye: öğrenci her olayı rahatça izlesin diye gerçeğinden çok daha yavaş.
  static const _period = 12.0, _slowPeriod = 24.0;

  /// Atımın içindeki hız: kısa QRS biraz yavaşlar, olaysız dinlenme (diastaz) biraz hızlanır.
  static double _pace(double ct) {
    if (ct >= .165 && ct < .235) return .6;
    if (ct >= .72 && ct < .985) return 1.8;
    return 1;
  }

  void _tick(Duration elapsed) {
    final dt = min((elapsed - _last).inMicroseconds / 1e6, .05);
    _last = elapsed;
    if (dt <= 0) return;
    if (!_playing) {
      // Duraklatılınca da kan çok hafif kıpırdar.
      _time += dt * .12;
      setState(() {});
      return;
    }
    var rate = _pace(_ct) / (_slow ? _slowPeriod : _period);
    final f = _focus;
    if (f != null && f.has(_ct)) rate *= .4;
    // Kan dokusunun ve jetlerin kendi hareketi de oynatma hızıyla yavaşlar (4,5 sn'lik atıma göre ölçekli).
    _time += dt * rate * 4.5;
    final dct = dt * rate;
    for (var i = 0; i < _bloods.length; i++) {
      final (dir, speed) = _bloods[i].flow(_ct);
      _flowOff[i] += dir * (speed * dct);
    }
    setState(() => _ct = (_ct + dct) % 1);
  }

  void _seekTo(double dx, double width) {
    if (width <= 0) return;
    final w = _clamp01(dx / width);
    setState(() {
      _playing = false;
      _ct = (w - _kStripLead + 1) % 1;
    });
  }

  void _toggle() {
    setState(() => _playing = !_playing);
    if (_playing && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_fontsChanged);
    _ticker.dispose();
    for (final (s, l) in _streams) {
      s.removeListener(l);
    }
    super.dispose();
  }

  String _phaseName(_Phase p) => switch (p.id) {
        'p' => t('P dalgası', 'P wave'),
        'pr' => t('PR segmenti', 'PR segment'),
        'qrs' => t('QRS kompleksi', 'QRS complex'),
        'st' => t('ST segmenti', 'ST segment'),
        't' => t('T dalgası', 'T wave'),
        _ => t('TP segmenti', 'TP segment'),
      };

  String _phaseEvent(_Phase p) => switch (p.id) {
        'p' => t('SA düğümü ateşler. Sinyal atriyumlara yayılır, atriyumlar kasılır.',
            'The SA node fires. The signal spreads through the atria and they squeeze.'),
        'pr' => t('AV düğümü sinyali kısa bir süre bekletir. Atriyumlar kanı ventriküllere sıkar.',
            'The AV node holds the signal for a moment. The atria push blood into the ventricles.'),
        'qrs' => t('Sinyal His–Purkinje yoluyla ventriküllere yayılır. Triküspit ve mitral kapak kapanır.',
            'The signal races through the His–Purkinje system into the ventricles. The tricuspid and mitral valves shut.'),
        'st' => t('Ventriküller kasılı. Kan aorta ve pulmoner artere atılır.',
            'The ventricles are squeezing. Blood is pushed into the aorta and the pulmonary artery.'),
        't' => t('Ventriküller yeniden şarj olur ve gevşer. Aort ve pulmoner kapak kapanır.',
            'The ventricles recharge and relax. The aortic and pulmonary valves close.'),
        _ => t('Kalp dinlenir. Kan atriyumlardan ventriküllere akar.', 'The heart rests. Blood flows from the atria into the ventricles.'),
      };

  @override
  Widget build(BuildContext context) {
    final phase = _phaseAt(_ct);
    final labels = _HeartLabels(
      ra: t('Sağ atriyum', 'Right atrium'),
      rv: t('Sağ ventrikül', 'Right ventricle'),
      la: t('Sol atriyum', 'Left atrium'),
      lv: t('Sol ventrikül', 'Left ventricle'),
      fromBody: t('Vücuttan', 'From the body'),
      toBody: t('Vücuda', 'To the body'),
      toLungs: t('Akciğerlere', 'To the lungs'),
      fromLungs: t('Akciğerlerden', 'From the lungs'),
      direction: Directionality.of(context),
    );
    final wiring = [
      t('SA düğümü', 'SA node'),
      t('AV düğümü', 'AV node'),
      t('His demeti', 'Bundle of His'),
      t('Sağ ve sol dal', 'Right and left bundle branches'),
      t('Purkinje lifleri', 'Purkinje fibers'),
    ];
    final lanes = (t('Atriyumlar kasılır', 'Atria contract'), t('Ventriküller kasılır', 'Ventricles contract'));
    final heart = _images['heart_real.png'];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, Space.md),
        decoration: BoxDecoration(
          gradient: const RadialGradient(
            center: Alignment(0, -.35),
            radius: 1.1,
            colors: [Color(0xFF1C2B4A), C.monitor],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: C.monitorFrame, width: 1.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          GestureDetector(
            onTap: _toggle,
            child: Semantics(
              label: '${_phaseName(phase)}. ${_phaseEvent(phase)}',
              child: AspectRatio(
                aspectRatio: _view.width / _view.height,
                child: heart == null
                    ? const SizedBox.shrink()
                    : CustomPaint(
                        painter: _HeartPainter(
                          heart: heart,
                          valves: _images['heart_valves.png'],
                          blood: _images['blood.jpg'],
                          ct: _ct,
                          time: _time,
                          flowOff: List.of(_flowOff),
                          scene: widget.scene,
                          labels: labels,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: Space.sm),
          if (widget.scene == 'wiring') _WiringLegend(names: wiring) else const _BloodLegend(),
          const SizedBox(height: Space.md),
          _Caption(name: _phaseName(phase), event: _phaseEvent(phase), color: phase.color, id: phase.id),
          const SizedBox(height: Space.md),
          LayoutBuilder(builder: (context, box) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _seekTo(d.localPosition.dx, box.maxWidth),
              onHorizontalDragStart: (d) => _seekTo(d.localPosition.dx, box.maxWidth),
              onHorizontalDragUpdate: (d) => _seekTo(d.localPosition.dx, box.maxWidth),
              child: SizedBox(
                height: 172,
                child: CustomPaint(painter: _StripPainter(_ct, _focus, phase, lanes, Directionality.of(context))),
              ),
            );
          }),
        ]),
      ),
      const SizedBox(height: Space.xs),
      Row(children: [
        IconButton(
          tooltip: _playing ? t('Durdur', 'Pause') : t('Oynat', 'Play'),
          onPressed: _toggle,
          icon: Icon(_playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: C.heart, size: 34),
        ),
        Expanded(
          child: Text(
            t('Şeride dokun ya da parmağını kaydır', 'Tap or drag along the strip'),
            style: Txt.small.copyWith(color: C.englishName),
          ),
        ),
        TextButton.icon(
          onPressed: () => setState(() => _slow = !_slow),
          icon: Icon(Icons.slow_motion_video_rounded, color: _slow ? C.heart : C.englishName),
          label: Text(t('Yavaş', 'Slow'), style: ts(14, 800, _slow ? C.heart : C.englishName)),
        ),
      ]),
    ]);
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.name, required this.event, required this.color, required this.id});
  final String name, event, id;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      // Açıklama satır sayısı evreden evreye değişir; şerit zıplamasın.
      constraints: const BoxConstraints(minHeight: 84),
      padding: const EdgeInsets.fromLTRB(Space.md, 10, Space.md, 11),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: .55), width: 1.2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, key: ValueKey(id), style: ts(15, 900, color, 1.15)),
        const SizedBox(height: 3),
        Text(event, style: ts(13.5, 700, Colors.white.withValues(alpha: .9), 1.32)),
      ]),
    );
  }
}

class _BloodLegend extends StatelessWidget {
  const _BloodLegend();

  @override
  Widget build(BuildContext context) {
    Widget item(Color c, String s) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 9, height: 9, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(s, style: ts(11.5, 800, Colors.white.withValues(alpha: .72))),
        ]);
    return Wrap(alignment: WrapAlignment.center, spacing: 14, runSpacing: 4, children: [
      item(_electric, t('Elektrik sinyali', 'Electrical signal')),
      item(_venousSwatch, t('Oksijensiz kan', 'Oxygen-poor blood')),
      item(_arterialSwatch, t('Oksijenli kan', 'Oxygen-rich blood')),
    ]);
  }
}

class _WiringLegend extends StatelessWidget {
  const _WiringLegend({required this.names});
  final List<String> names;

  @override
  Widget build(BuildContext context) {
    return Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 5, children: [
      for (var i = 0; i < names.length; i++)
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 17,
            height: 17,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: _electric, shape: BoxShape.circle),
            child: Text('${i + 1}', style: ts(10.5, 900, C.monitor, 1)),
          ),
          const SizedBox(width: 5),
          Text(names[i], style: ts(12, 800, Colors.white.withValues(alpha: .8))),
        ]),
    ]);
  }
}

class _HeartLabels {
  const _HeartLabels({
    required this.ra,
    required this.rv,
    required this.la,
    required this.lv,
    required this.fromBody,
    required this.toBody,
    required this.toLungs,
    required this.fromLungs,
    required this.direction,
  });
  final String ra, rv, la, lv, fromBody, toBody, toLungs, fromLungs;
  final TextDirection direction;
}

// ─────────────────────────── Kalp çizimi ───────────────────────────

/// Oksijensiz kan: koyu, morumsu kırmızı. Oksijenli kan: parlak kırmızı.
const _venousCf = ColorFilter.matrix([
  .8, 0, .1, 0, 0, //
  0, .42, 0, 0, 0, //
  .3, 0, .62, 0, 12, //
  0, 0, 0, 1, 0,
]);
const _arterialCf = ColorFilter.matrix([
  1.22, 0, 0, 0, 14, //
  0, 1.0, 0, 0, 3, //
  0, 0, 1.0, 0, 2, //
  0, 0, 0, 1, 0,
]);
const _venousJetCf = ColorFilter.matrix([
  1.08, 0, .12, 0, 26, //
  0, .55, 0, 0, 6, //
  .36, 0, .78, 0, 30, //
  0, 0, 0, 1, 0,
]);
const _arterialJetCf = ColorFilter.matrix([
  1.5, 0, 0, 0, 40, //
  0, 1.25, 0, 0, 18, //
  0, 0, 1.2, 0, 16, //
  0, 0, 0, 1, 0,
]);

class _HeartPainter extends CustomPainter {
  _HeartPainter({
    required this.heart,
    required this.valves,
    required this.blood,
    required this.ct,
    required this.time,
    required this.flowOff,
    required this.scene,
    required this.labels,
  });
  final ui.Image heart;
  final ui.Image? valves, blood;
  final double ct, time;
  final List<Offset> flowOff;
  final String scene;
  final _HeartLabels labels;

  late final _Mech m = _Mech(ct);

  Offset _w(Offset p) => p + _disp(p, m);

  Path _poly(List<Offset> pts) {
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final p = _w(pts[i]);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  /// Köşeleri yumuşatılmış, bükülmüş çokgen. Hep aynı yönde dolanır; böylece iki çokgen tek yola eklenince
  /// (nonZero) birleşimleri olur, pahalı yol işlemine gerek kalmaz.
  Path _smoothPoly(List<Offset> pts) {
    var w = [for (final p in pts) _w(p)];
    var area = 0.0;
    for (var i = 0; i < w.length; i++) {
      final a = w[i], b = w[(i + 1) % w.length];
      area += a.dx * b.dy - b.dx * a.dy;
    }
    if (area < 0) w = w.reversed.toList();
    final path = Path();
    final n = w.length;
    for (var i = 0; i < n; i++) {
      final a = w[i], b = w[(i + 1) % n];
      final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
      if (i == 0) {
        final prev = w[n - 1];
        path.moveTo((prev.dx + a.dx) / 2, (prev.dy + a.dy) / 2);
      }
      path.quadraticBezierTo(a.dx, a.dy, mid.dx, mid.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / _view.width;
    canvas.save();
    canvas.scale(s);
    canvas.translate(-_view.left, -_view.top);

    final b = blood;
    // Kalp, damarlardaki kan ve kas ışığı aynı katmanda: hepsi yalnızca görselin opak piksellerine düşer.
    canvas.saveLayer(_view.inflate(2), Paint());
    _mesh(canvas, heart, _w);
    if (b != null) {
      _vesselBlood(canvas, b);
      _pulses(canvas);
    }
    _electricity(canvas);
    canvas.restore();

    if (b != null) {
      for (var i = 0; i < _bloods.length; i++) {
        if (!_bloods[i].vessel) _chamberBlood(canvas, b, i);
      }
      _inflowJets(canvas, b);
    }
    final v = valves;
    if (v != null) _mesh(canvas, v, (p) => _w(p) + _valveDisp(p, m));
    if (b != null) _outflowJets(canvas, b);

    _conduction(canvas);
    if (scene == 'path') _pathLabels(canvas);
    if (scene == 'wiring') _badges(canvas);
    canvas.restore();
  }

  void _mesh(Canvas canvas, ui.Image img, Offset Function(Offset) map) {
    final pos = Float32List(_gridPts.length * 2);
    for (var i = 0; i < _gridPts.length; i++) {
      final p = map(_gridPts[i]);
      pos[i * 2] = p.dx;
      pos[i * 2 + 1] = p.dy;
    }
    final vertices = ui.Vertices.raw(ui.VertexMode.triangles, pos, textureCoordinates: _texFor(img.width), indices: _gridIdx);
    canvas.drawVertices(
      vertices,
      BlendMode.srcOver,
      Paint()..shader = ImageShader(img, TileMode.clamp, TileMode.clamp, Matrix4.identity().storage, filterQuality: FilterQuality.medium),
    );
    vertices.dispose();
  }

  /// [mask] yolunun (yumuşak kenarlı) içine [content] çizer; [cut] maskeden çıkarılır. [layer] katmanın nasıl
  /// birleşeceğini belirler.
  void _masked(Canvas canvas, Path mask, Paint maskPaint, void Function() content, {Paint? layer, Path? cut}) {
    final r = mask.getBounds().inflate(4);
    canvas.saveLayer(r, layer ?? Paint());
    canvas.drawPath(mask, maskPaint);
    if (cut != null) {
      canvas.drawPath(
          cut,
          Paint()
            ..blendMode = BlendMode.dstOut
            ..maskFilter = maskPaint.maskFilter);
    }
    canvas.saveLayer(r, Paint()..blendMode = BlendMode.srcIn);
    content();
    canvas.restore();
    canvas.restore();
  }

  // ─── Elektrik ───

  void _electricity(Canvas canvas) {
    // Atriyumlar: SA düğümünden dalga gibi yayılır, QRS sırasında sessizce söner.
    final front = _atrialFront(ct), charge = _atrialCharge(ct);
    if (front > 0 && charge > 0) {
      final atria = Path();
      for (final poly in _atrialMuscle) {
        atria.addPath(_poly(poly), Offset.zero);
      }
      _wave(canvas, atria, _w(_sa), front * 50, charge, front < 1, Colors.white);
    }
    // Ventriküller: septumdan dışa yayılır (QRS), plato boyunca hafifler, T'de geri çekilir.
    final grow = _ventFront(ct), repol = _ventRepol(ct);
    if (grow > 0 && repol < 1) {
      final ivc = _smoothPoly(_tube(const [Offset(31.2, 99.0), ..._ivcLine], [5.6]));
      const maxR = 34.0;
      final r = repol > 0 ? (1 - repol) * maxR : grow * maxR;
      final ring = (grow < 1 && repol == 0) || (repol > 0 && repol < 1);
      _wave(canvas, _poly(_ventMuscle), _w(_ventOrigin), r, .9 - .3 * _ramp(ct, .235, .3), ring, repol > 0 ? _recharge : Colors.white,
          cut: ivc);
    }
  }

  /// Kasın elektrik ışığı: [c]'den [r] yarıçapına kadar, kas bölgesinde yumuşak kenarlı; [ring] ilerleyen cephe.
  void _wave(Canvas canvas, Path region, Offset c, double r, double alpha, bool ring, Color ringColor, {Path? cut}) {
    _masked(canvas, region, Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.3), cut: cut, () {
      canvas.drawCircle(
          c,
          r,
          Paint()
            ..shader = ui.Gradient.radial(c, max(r, .1), [
              _electric.withValues(alpha: .2 * alpha),
              _electric.withValues(alpha: .34 * alpha),
            ]));
      if (ring) {
        canvas.drawCircle(
            c,
            r,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.2
              ..color = ringColor.withValues(alpha: .8 * alpha)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1));
      }
    }, layer: Paint()..blendMode = BlendMode.srcATop);
  }

  // ─── Kan ───

  /// Kan dokusu: iki katman farklı ölçek ve hızda akar, birbirinin içinden geçen girdaplar oluşur.
  /// [area] verilirse yalnızca onun içine, [blur] kadar yumuşak kenarla çizilir (ara katman gerekmez).
  void _bloodFill(Canvas canvas, ui.Image tex, Offset off, Offset dir, ColorFilter cf,
      {Path? area, double blur = 0, double alpha = 1, double scale = 1, double seed = 0}) {
    final mf = blur > 0 ? MaskFilter.blur(BlurStyle.normal, blur) : null;
    void fill(Paint p) => area == null ? canvas.drawPaint(p) : canvas.drawPath(area, p..maskFilter = mf);
    final k = 24 / tex.width * scale;
    final m1 = Matrix4.identity()
      ..translateByDouble(off.dx + seed * 13, off.dy + seed * 7, 0, 1)
      ..scaleByDouble(k, k, 1, 1);
    fill(Paint()
      ..shader = ImageShader(tex, TileMode.repeated, TileMode.repeated, m1.storage, filterQuality: FilterQuality.medium)
      ..colorFilter = cf
      ..color = Colors.white.withValues(alpha: alpha));
    final drift = Offset(-dir.dy, dir.dx) * (time * 1.3);
    final off2 = off * .55 + drift;
    final m2 = Matrix4.identity()
      ..translateByDouble(off2.dx + seed * 5, off2.dy - seed * 11, 0, 1)
      ..rotateZ(pi / 2 + seed)
      ..scaleByDouble(k * .62, k * .62, 1, 1);
    fill(Paint()
      ..shader = ImageShader(tex, TileMode.repeated, TileMode.repeated, m2.storage, filterQuality: FilterQuality.medium)
      ..colorFilter = cf
      ..blendMode = BlendMode.overlay
      ..color = Colors.white.withValues(alpha: .55 * alpha));
  }

  /// Damar duvarının ardında akan kan: tek katmanda, yalnızca damar piksellerine; damarın kendi rengi ve gölgesi
  /// altta görünmeye devam eder.
  void _vesselBlood(Canvas canvas, ui.Image tex) {
    canvas.saveLayer(
        _view.inflate(2),
        Paint()
          ..blendMode = BlendMode.srcATop
          ..color = Colors.white.withValues(alpha: .5));
    for (var i = 0; i < _bloods.length; i++) {
      final b = _bloods[i];
      if (!b.vessel) continue;
      final (dir, _) = b.flow(ct);
      _bloodFill(canvas, tex, flowOff[i], dir, b.arterial ? _arterialCf : _venousCf,
          area: _smoothPoly(b.outline), blur: .9, scale: .7, seed: i.toDouble());
    }
    canvas.restore();
  }

  void _chamberBlood(Canvas canvas, ui.Image tex, int i) {
    final b = _bloods[i];
    final path = _smoothPoly(b.outline);
    final (dir, _) = b.flow(ct);
    final r = path.getBounds();
    _bloodFill(canvas, tex, flowOff[i], dir, b.arterial ? _arterialCf : _venousCf, area: path, blur: .45, alpha: .93, seed: i.toDouble());
    // Derinlik: kenarlar koyu, ortası hafif parlak; duvar dibinde ince gölge.
    canvas.save();
    canvas.clipPath(path);
    canvas.drawRect(
        r,
        Paint()
          ..shader = ui.Gradient.radial(r.center - Offset(r.width * .12, r.height * .14), max(r.width, r.height) * .62, [
            Colors.white.withValues(alpha: .06),
            Colors.transparent,
            Colors.black.withValues(alpha: .28),
          ], const [
            0,
            .5,
            1,
          ]));
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = Colors.black.withValues(alpha: .38)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.0));
    canvas.restore();
  }

  /// Bir merkez çizgisi boyunca, başta [w0] uçta [w1] genişlikte kan jeti; [reach] çizginin ne kadarına uzandığı.
  (Path, _Poly) _jetPath(List<Offset> line, double w0, double w1, double reach) {
    final full = _Poly([for (final p in line) _w(p)]);
    final total = full.length * reach;
    const n = 18;
    final center = <Offset>[];
    final left = <Offset>[], right = <Offset>[];
    for (var i = 0; i <= n; i++) {
      final u = i / n;
      final d = total * u / full.length;
      final p = full.at(d), q = full.at(d + .02);
      final tv = q - p;
      final l = tv.distance;
      final nrm = l == 0 ? const Offset(1, 0) : Offset(-tv.dy / l, tv.dx / l);
      // Kapaktan çıkınca biraz genişler, uca doğru incelir.
      final wv = (w0 + (w1 - w0) * u) * (u < .15 ? .75 + u / .15 * .25 : 1) * (u > .75 ? sqrt(max(0, 1 - (u - .75) / .25)) : 1);
      center.add(p);
      left.add(p + nrm * wv);
      right.add(p - nrm * wv);
    }
    final path = Path()..moveTo(left.first.dx, left.first.dy);
    for (var i = 1; i < left.length; i++) {
      final a = left[i - 1], c = left[i];
      path.quadraticBezierTo(a.dx, a.dy, (a.dx + c.dx) / 2, (a.dy + c.dy) / 2);
    }
    path.lineTo(left.last.dx, left.last.dy);
    for (final p in right.reversed) {
      path.lineTo(p.dx, p.dy);
    }
    return (path..close(), _Poly(center));
  }

  /// Kapaktan geçen kan: yumuşak kenarlı, hızlı akan, daha açık renkli bir sütun ve içinde akış çizgileri.
  void _jet(Canvas canvas, ui.Image tex, Path chamber, List<Offset> line, double w0, double w1, double reach, Offset dir, bool arterial,
      double strength, double seed) {
    if (strength <= .02) return;
    final (jet, axis) = _jetPath(line, w0, w1, reach);
    final a = axis.pts.first, z = axis.pts.last;
    canvas.save();
    canvas.clipPath(chamber);
    _masked(
      canvas,
      jet,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2)
        ..shader = ui.Gradient.linear(a, z, [
          Colors.white.withValues(alpha: strength),
          Colors.white.withValues(alpha: .85 * strength),
          Colors.white.withValues(alpha: 0),
        ], const [
          0,
          .6,
          1
        ]),
      () {
        _bloodFill(canvas, tex, dir * (time * 30 + seed * 9), dir, arterial ? _arterialJetCf : _venousJetCf, scale: .55, seed: seed);
        // Jetin ortası daha hızlı ve parlak.
        canvas.drawPath(
            axis.upTo(1),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = w0 * .9
              ..strokeCap = StrokeCap.round
              ..blendMode = BlendMode.screen
              ..color = (arterial ? const Color(0xFFFF7060) : const Color(0xFF9A4A80)).withValues(alpha: arterial ? .35 : .22)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4));
        // Akış çizgileri: jet boyunca kayan ince parlak izler.
        final streak = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = .7
          ..color = (arterial ? const Color(0xFFFFC2B8) : const Color(0xFFE6B8DA)).withValues(alpha: .8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .35);
        for (var lane = -2; lane <= 2; lane++) {
          for (var k = 0; k < 3; k++) {
            final u0 = ((time * 1.6 + strength * .9) + k / 3 + lane * .37 + seed * .21) % 1;
            final u1 = min(1.0, u0 + .16);
            final path = Path();
            for (var j = 0; j <= 4; j++) {
              final u = u0 + (u1 - u0) * j / 4;
              final p = axis.at(u), q = axis.at(min(1, u + .02));
              final tv = q - p;
              final l = max(tv.distance, 1e-6);
              final nrm = Offset(-tv.dy / l, tv.dx / l);
              final half = (w0 + (w1 - w0) * u) * .42 * lane / 2;
              final pt = p + nrm * half;
              j == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
            }
            canvas.drawPath(path, streak);
          }
        }
      },
    );
    canvas.restore();
  }

  void _inflowJets(Canvas canvas, ui.Image tex) {
    final f = _avFlow(ct);
    if (f <= .02) return;
    // Dolum dalgası (E ve A) kapaktan apekse doğru uzanır.
    final reach = .4 + .6 * _clamp01(f * 1.3);
    _jet(canvas, tex, _smoothPoly(_rvPts), const [Offset(35.0, 60.8), Offset(37.4, 69.0), Offset(40.6, 79.0)], 3.6, 1.8, reach,
        _dir(.27, .96), false, f, 1);
    _jet(canvas, tex, _smoothPoly(_lvPts), const [Offset(66.6, 52.6), Offset(67.2, 63.0), Offset(68.4, 80.0)], 4.0, 2.0, reach,
        _dir(.04, 1), true, f, 2);
  }

  void _outflowJets(Canvas canvas, ui.Image tex) {
    final e = _ejection(ct);
    if (e <= .02) return;
    final rv = _smoothPoly(_rvPts)..addPath(_smoothPoly(_bloods.firstWhere((b) => b.id == 'pa').outline), Offset.zero);
    final lv = _smoothPoly(_lvPts)..addPath(_smoothPoly(_bloods.firstWhere((b) => b.id == 'ao').outline), Offset.zero);
    _jet(canvas, tex, rv, const [Offset(41.0, 78.0), Offset(45.4, 66.0), Offset(48.0, 54.0), Offset(48.8, 44.0), Offset(50.6, 37.0)], 5.0, 3.0,
        .55 + .45 * e, _dir(.21, -.98), false, e, 3);
    _jet(canvas, tex, lv, const [Offset(67.6, 77.0), Offset(63.0, 64.0), Offset(58.6, 54.5), Offset(56.2, 46.5), Offset(55.0, 41.0)], 5.0,
        2.4, .55 + .45 * e, _dir(-.37, -.93), true, e, 4);
  }

  /// Atımla aort ve pulmoner gövde boyunca ilerleyen basınç dalgası (damar duvarı kısa bir an parlar).
  void _pulses(Canvas canvas) {
    final e = _slOpen(ct);
    if (e <= 0) return;
    final u = _ramp(ct, .265, .5);
    for (final (line, arterial) in [(_aoLine, true), (_paLine, false)]) {
      final pts = [for (final p in line) _w(p)];
      final idx = u * (pts.length - 1);
      final i0 = idx.floor().clamp(0, pts.length - 2);
      final c = Offset.lerp(pts[i0], pts[i0 + 1], idx - i0)!;
      final tube = Path();
      for (final b in _bloods) {
        if (arterial ? (b.id == 'ao' || b.id.startsWith('br')) : b.id == 'pa') tube.addPath(_smoothPoly(b.outline), Offset.zero);
      }
      canvas.save();
      canvas.clipPath(tube);
      canvas.drawCircle(
          c,
          9,
          Paint()
            ..blendMode = BlendMode.srcATop
            ..shader = ui.Gradient.radial(c, 9, [
              (arterial ? const Color(0xFFFF6A5E) : const Color(0xFFC77BB4)).withValues(alpha: .34 * e),
              Colors.transparent,
            ]));
      canvas.restore();
    }
  }

  // ─── İleti sistemi ───

  void _conduction(Canvas canvas) {
    final wiring = scene == 'wiring';
    Paint line(double width, Color color, {double blur = 0}) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color
      ..maskFilter = blur > 0 ? MaskFilter.blur(BlurStyle.normal, blur) : null;
    final polys = [for (final wire in _wires) _Poly([for (final p in wire.pts) _w(p)])];
    // "Elektrik yolu" sahnesinde yolun tamamı, dokunun üstünde koyu kılıflı ince bir hat olarak hep görünür.
    if (wiring) {
      for (var i = 0; i < _wires.length; i++) {
        final path = polys[i].upTo(1), w = _wires[i].width;
        canvas.drawPath(path, line(w + (_wires[i].twig ? .4 : .7), const Color(0xFF2A1A08).withValues(alpha: .55)));
        canvas.drawPath(path, line(w, const Color(0xFFE9C94A).withValues(alpha: .85)));
      }
    }
    // Sinyal: geçtiği yer parlar, hemen ardından söner (kasın kendisi zaten yanıyor).
    for (var i = 0; i < _wires.length; i++) {
      final wire = _wires[i];
      final p = _ramp(ct, wire.t0, wire.t1);
      final glow = 1 - .75 * _ramp(ct, wire.t1, wire.t1 + .04) - .25 * _ramp(ct, wire.t1 + .04, wire.t1 + .1);
      if (p <= 0 || glow <= 0) continue;
      final lit = polys[i].upTo(p);
      canvas.drawPath(lit, line(wire.width * 2.6, _electric.withValues(alpha: .4 * glow), blur: 1.3));
      canvas.drawPath(lit, line(wire.width, Color.lerp(_electric, Colors.white, .35)!.withValues(alpha: glow)));
      if (p < 1 && !wire.twig) _spark(canvas, polys[i].at(p), .8);
    }

    // SA düğümü: atımı başlatır. Dinlenme sırasında yavaşça "dolar" (doğal pil).
    final saCharge = _ramp(ct, .6, 1.0) * .55 + (ct < .04 ? 1 - ct / .04 : 0);
    _node(canvas, _w(_sa), 1.9, saCharge);
    if (ct < .035) _spark(canvas, _w(_sa), 1.6);
    // AV düğümü: sinyali bekletir (PR segmenti).
    final hold = ct >= .05 && ct < .155;
    final pulse = hold ? .65 + .35 * sin((ct - .05) / .105 * pi * 5).abs() : (ct >= .155 && ct < .2 ? 1 - _ramp(ct, .155, .2) : 0.0);
    _node(canvas, _w(_avNode), 1.7, pulse);
    if (hold) _spark(canvas, _w(_avNode), .9 + .3 * pulse);
  }

  void _node(Canvas canvas, Offset c, double r, double glow) {
    if (glow > 0) {
      canvas.drawCircle(
          c,
          r * 2.4,
          Paint()
            ..color = _electric.withValues(alpha: .45 * glow)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
    }
    canvas.drawCircle(c, r, Paint()..color = Color.lerp(const Color(0xFFB59A2E), _electric, .4 + .6 * glow)!);
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .45
          ..color = const Color(0xFF3A2E05));
  }

  void _spark(Canvas canvas, Offset p, double k) {
    canvas.drawCircle(
        p,
        2.4 * k,
        Paint()
          ..color = _electric.withValues(alpha: .5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4));
    canvas.drawCircle(p, .8 * k, Paint()..color = const Color(0xFFFFFBE0));
  }

  // ─── Yazılar ───

  /// Etiket yazısı: sığana kadar küçülür; kelimeler satır sonunda bölünmez. Her karede yeniden dizilmez.
  TextPainter _text(String s, double size, double maxW, {Color color = Colors.white, int lines = 2}) =>
      _cachedText('h|$s|$size|$maxW|${color.toARGB32()}|$lines|${labels.direction}', () => _layoutLabel(s, size, maxW, color, lines));

  TextPainter _layoutLabel(String s, double size, double maxW, Color color, int lines) {
    TextStyle style(double f) => ts(f, 900, color, 1.05).copyWith(shadows: const [Shadow(color: Color(0xDD000000), blurRadius: 1.4)]);
    bool wordsFit(double f) {
      for (final w in s.split(RegExp(r'\s+'))) {
        final p = TextPainter(text: TextSpan(text: w, style: style(f)), textDirection: labels.direction)..layout();
        if (p.width > maxW) return false;
      }
      return true;
    }

    TextPainter? tp;
    for (var f = size; f >= size * .6; f -= size * .05) {
      tp = TextPainter(
        text: TextSpan(text: s, style: style(f)),
        textAlign: TextAlign.center,
        textDirection: labels.direction,
        maxLines: lines,
        ellipsis: '…',
      )..layout(maxWidth: maxW);
      if (!tp.didExceedMaxLines && wordsFit(f)) break;
    }
    return tp!;
  }

  /// Koyu, yarı saydam zemin üstünde yazı.
  void _pill(Canvas canvas, String s, Offset c, double maxW, {double size = 2.9, Color color = Colors.white}) {
    final tp = _text(s, size, maxW, color: color);
    final r = Rect.fromCenter(center: c, width: tp.width + 2.6, height: tp.height + 1.2);
    canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.6)), Paint()..color = const Color(0xB0101826));
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
  }

  void _lead(Canvas canvas, Offset from, Offset to) {
    canvas.drawLine(
        from,
        to,
        Paint()
          ..strokeWidth = .35
          ..color = Colors.white.withValues(alpha: .7));
    canvas.drawCircle(to, .7, Paint()..color = Colors.white.withValues(alpha: .9));
  }

  void _pathLabels(Canvas canvas) {
    _pill(canvas, labels.ra, _w(const Offset(32.2, 50.0)), 15.5);
    _pill(canvas, labels.la, _w(const Offset(65.8, 43.5)), 15.5);
    _pill(canvas, labels.rv, _w(const Offset(40.2, 74.0)), 15);
    _pill(canvas, labels.lv, _w(const Offset(67.6, 70.0)), 15);
    const soft = Color(0xFFE0D2FF), warm = Color(0xFFFFD9DE);
    void vessel(String s, Offset label, Offset target, Color c) {
      _lead(canvas, label, _w(target));
      _pill(canvas, s, label, 17, size: 2.6, color: c);
    }

    vessel(labels.fromBody, const Offset(17.5, 12.0), const Offset(31.0, 19.0), soft);
    vessel(labels.fromBody, const Offset(16.0, 93.5), const Offset(27.5, 89.0), soft);
    vessel(labels.toLungs, const Offset(86.0, 17.0), const Offset(75.5, 24.5), soft);
    vessel(labels.fromLungs, const Offset(88.0, 51.0), const Offset(81.0, 42.5), warm);
    vessel(labels.toBody, const Offset(76.0, 5.0), const Offset(61.5, 7.0), warm);
  }

  void _badges(Canvas canvas) {
    void badge(int n, Offset at, Offset? target) {
      if (target != null) _lead(canvas, at, target);
      canvas.drawCircle(at, 2.5, Paint()..color = _electric);
      canvas.drawCircle(
          at,
          2.5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = .45
            ..color = C.monitor);
      final tp = _cachedText(
          'b|$n',
          () => TextPainter(
                text: TextSpan(text: '$n', style: ts(3.2, 900, C.monitor, 1)),
                textDirection: TextDirection.ltr,
              )..layout());
      tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
    }

    badge(1, const Offset(17.5, 31.0), _w(_sa));
    badge(2, _w(const Offset(34.0, 55.0)), _w(_avNode));
    badge(3, _w(const Offset(47.0, 53.5)), _w(const Offset(46.8, 59.2)));
    badge(4, _w(const Offset(57.0, 73.5)), null);
    badge(5, const Offset(87.5, 76.0), _w(const Offset(78.8, 75.0)));
  }

  @override
  bool shouldRepaint(covariant _HeartPainter old) => true;
}

/// Bir çizgi boyunca kesir noktası.
class _Poly {
  _Poly(this.pts) {
    for (var i = 1; i < pts.length; i++) {
      _len.add(_len.last + (pts[i] - pts[i - 1]).distance);
    }
  }
  final List<Offset> pts;
  final List<double> _len = [0];
  double get length => _len.last;

  Offset at(double u) {
    final d = _clamp01(u) * length;
    for (var i = 1; i < pts.length; i++) {
      if (d <= _len[i]) {
        final seg = _len[i] - _len[i - 1];
        final k = seg == 0 ? 0.0 : (d - _len[i - 1]) / seg;
        return Offset.lerp(pts[i - 1], pts[i], k)!;
      }
    }
    return pts.last;
  }

  Path upTo(double u) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    final d = _clamp01(u) * length;
    for (var i = 1; i < pts.length; i++) {
      if (d >= _len[i]) {
        path.lineTo(pts[i].dx, pts[i].dy);
      } else {
        final p = at(u);
        path.lineTo(p.dx, p.dy);
        break;
      }
    }
    return path;
  }
}

// ─────────────────────────── EKG şeridi ───────────────────────────

/// Şeridin sol kenarı atımın başlangıcından bu kadar önce: P dalgası rahatça görünsün.
const double _kStripLead = .1;

class _StripPainter extends CustomPainter {
  _StripPainter(this.ct, this.focus, this.active, this.lanes, this.direction);
  final double ct;
  final _Phase? focus;
  final _Phase active;
  final (String, String) lanes;
  final TextDirection direction;

  double _x(double tau, double w) => (tau + _kStripLead) * w;

  /// Şeritteki parçalar: bir evrenin ekrandaki aralık(lar)ı.
  List<(double, double)> _spans(_Phase p, double w) {
    if (p.id == 'tp') return [(0, _x(0, w)), (_x(p.start, w), w)];
    return [(_x(p.start, w), _x(p.end, w))];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    const traceTop = 6.0, labelTop = 96.0, labelBottom = 118.0;
    const traceH = labelTop - traceTop - 6;
    final rect = RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), const Radius.circular(12));
    canvas.drawRRect(rect, Paint()..color = const Color(0xFF07101D));
    canvas.save();
    canvas.clipRRect(rect);

    // Izgara: bu şerit 1 saniye = 5 büyük kare.
    final minor = Paint()
      ..color = C.gridMinor
      ..strokeWidth = .6;
    final major = Paint()
      ..color = C.gridMajor
      ..strokeWidth = 1;
    final step = w / 25;
    for (var i = 0; i <= 25; i++) {
      canvas.drawLine(Offset(i * step, 0), Offset(i * step, labelTop), i % 5 == 0 ? major : minor);
    }
    for (var y = labelTop; y >= 0; y -= step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), ((labelTop - y) / step).round() % 5 == 0 ? major : minor);
    }

    // Evre bantları: o anki evre belirgin, sayfanın konusu olan evre hafif renkli.
    for (final p in _phases) {
      final isFocus = focus?.id == p.id, isActive = active.id == p.id;
      if (!isFocus && !isActive) continue;
      for (final (a, b) in _spans(p, w)) {
        final band = Rect.fromLTRB(a, 0, b, labelTop);
        if (isActive) {
          canvas.drawRect(
              band,
              Paint()
                ..shader = ui.Gradient.linear(band.topCenter, band.bottomCenter, [
                  p.color.withValues(alpha: .1),
                  p.color.withValues(alpha: .28),
                ]));
          final edge = Paint()
            ..color = p.color.withValues(alpha: .6)
            ..strokeWidth = 1;
          if (a > 1) canvas.drawLine(Offset(a, 0), Offset(a, labelTop), edge);
          if (b < w - 1) canvas.drawLine(Offset(b, 0), Offset(b, labelTop), edge);
        } else {
          canvas.drawRect(band, Paint()..color = p.color.withValues(alpha: .09));
        }
      }
    }

    const baseY = traceTop + traceH * .7;
    const pxMv = traceH * .66;
    double y(double tau) => baseY - ecgAt(tau) * pxMv;
    Path seg(double a, double b) {
      final path = Path();
      final n = max(2, ((b - a) / 1.5).ceil());
      for (var i = 0; i <= n; i++) {
        final x = a + (b - a) * i / n;
        final tau = x / w - _kStripLead;
        i == 0 ? path.moveTo(x, y(tau)) : path.lineTo(x, y(tau));
      }
      return path;
    }

    Paint stroke(Color c, double width, {double alpha = 1, double blur = 0}) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = c.withValues(alpha: alpha)
      ..maskFilter = blur > 0 ? MaskFilter.blur(BlurStyle.normal, blur) : null;

    final head = ((ct + _kStripLead) % 1) * w;
    // Atımın tamamı soluk; sayfanın konusu olan evre kendi renginde.
    canvas.drawPath(seg(0, w), stroke(C.trace, 2, alpha: .4));
    if (focus != null && focus!.id != active.id) {
      for (final (a, b) in _spans(focus!, w)) {
        canvas.drawPath(seg(a, b), stroke(focus!.color, 2.4, alpha: .55));
      }
    }
    // O anda kalpte olan dalga: bütünüyle, kendi renginde parlar.
    for (final (a, b) in _spans(active, w)) {
      final now = seg(a, b);
      canvas.drawPath(now, stroke(active.color, 12, alpha: .3, blur: 5));
      canvas.drawPath(now, stroke(active.color, 5, alpha: .55, blur: 1.5));
      canvas.drawPath(now, stroke(Color.lerp(active.color, Colors.white, .3)!, 3));
    }

    // Evre adları.
    canvas.drawRect(Rect.fromLTRB(0, labelTop, w, h), Paint()..color = const Color(0xFF0B1628));
    // Dar evrelerde (PR, QRS) yazılar çakışmasın: önce merkezler, sonra aralarına en az 3 px boşluk.
    final painters = <TextPainter>[];
    final centers = <double>[];
    for (final p in _phases) {
      final spans = _spans(p, w);
      final (a, b) = spans.reduce((x, y) => (x.$2 - x.$1) >= (y.$2 - y.$1) ? x : y);
      final now = active.id == p.id, on = now || focus?.id == p.id;
      final size = (p.id.length > 2 ? 11.0 : 12.0) + (now ? 1.5 : 0);
      final color = now ? Color.lerp(p.color, Colors.white, .25)! : (on ? p.color : Colors.white.withValues(alpha: .38));
      painters.add(_cachedText(
          's|${p.label}|$size|${color.toARGB32()}',
          () => TextPainter(
                text: TextSpan(text: p.label, style: ts(size, 900, color, 1)),
                textDirection: TextDirection.ltr,
              )..layout()));
      centers.add((a + b) / 2);
    }
    for (var pass = 0; pass < 6; pass++) {
      for (var i = 1; i < centers.length; i++) {
        final need = (painters[i - 1].width + painters[i].width) / 2 + 14 - (centers[i] - centers[i - 1]);
        if (need > 0) {
          centers[i - 1] -= need / 2;
          centers[i] += need / 2;
        }
      }
    }
    for (var k = 0; k < _phases.length; k++) {
      final p = _phases[k];
      final spans = _spans(p, w);
      final now = active.id == p.id, on = now || focus?.id == p.id;
      final tp = painters[k];
      final cx = centers[k];
      const mid = (labelTop + labelBottom) / 2;
      if (on) {
        final pill = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, mid), width: tp.width + 10, height: 20), const Radius.circular(10));
        canvas.drawRRect(pill, Paint()..color = p.color.withValues(alpha: now ? .34 : .16));
        if (now) {
          canvas.drawRRect(
              pill,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.2
                ..color = p.color.withValues(alpha: .9));
        }
      }
      tp.paint(canvas, Offset(cx - tp.width / 2, mid - tp.height / 2));
      for (final (sa, _) in spans) {
        if (sa > 1) canvas.drawLine(Offset(sa, labelTop + 4), Offset(sa, labelBottom - 4), Paint()..color = Colors.white.withValues(alpha: .12));
      }
    }

    // Kasılma şeritleri: kalbin hareketi EKG'nin neresine denk geliyor.
    _lane(canvas, w, 124, lanes.$1, _atrialOn, _atrialOff, const Color(0xFF59B8FF), _atrialSqueeze(ct));
    _lane(canvas, w, 148, lanes.$2, _ventOn, _ventOff, const Color(0xFFFF5577), _clamp01(_ventSqueeze(ct)));

    // Kalem ucu ve tüm şeritleri kesen zaman çizgisi.
    final hy = y(head / w - _kStripLead);
    canvas.drawLine(Offset(head, 0), Offset(head, h), Paint()..color = Colors.white.withValues(alpha: .22)..strokeWidth = 1);
    canvas.drawCircle(Offset(head, hy), 7, Paint()..color = active.color.withValues(alpha: .35)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    canvas.drawCircle(Offset(head, hy), 3.4, Paint()..color = Colors.white);
    canvas.restore();
  }

  void _lane(Canvas canvas, double w, double top, String label, double on, double off, Color color, double level) {
    const hgt = 18.0;
    final track = RRect.fromRectAndRadius(Rect.fromLTWH(4, top, w - 8, hgt), const Radius.circular(9));
    canvas.drawRRect(track, Paint()..color = Colors.white.withValues(alpha: .045));
    final a = _x(on, w), b = _x(off, w);
    final bar = RRect.fromRectAndRadius(Rect.fromLTRB(a, top, b, top + hgt), const Radius.circular(9));
    final activeNow = level > .05;
    canvas.drawRRect(bar, Paint()..color = color.withValues(alpha: activeNow ? .34 + .4 * level : .26));
    canvas.drawRRect(
        bar,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = color.withValues(alpha: activeNow ? .95 : .55));
    // Etiket boşta kalan sağ tarafta.
    final room = w - b - 14;
    final tp = _cachedText('l|$label|$activeNow|${color.toARGB32()}|$room|$direction', () {
      TextPainter? tp;
      for (var f = 11.5; f >= 8.5; f -= .5) {
        tp = TextPainter(
          text: TextSpan(text: label, style: ts(f, 800, activeNow ? color : Colors.white.withValues(alpha: .6), 1)),
          textDirection: direction,
          maxLines: 1,
          ellipsis: '…',
        )..layout(maxWidth: room);
        if (!tp.didExceedMaxLines && tp.width <= room) break;
      }
      return tp!;
    });
    tp.paint(canvas, Offset(w - 10 - tp.width, top + (hgt - tp.height) / 2));
  }

  @override
  bool shouldRepaint(covariant _StripPainter old) => old.ct != ct || old.focus != focus || old.active != active || old.lanes != lanes;
}
