import 'dart:math';

/// Üretilmiş EKG sinyali. Değerler mV cinsindendir, [fs] örnekleme hızı.
class EcgSignal {
  const EcgSignal(this.y, this.fs);
  final List<double> y;
  final int fs;
  double get seconds => y.length / fs;
}

class _Buf {
  _Buf(double seconds, this.fs) : y = List<double>.filled((seconds * fs).round(), 0.0);
  final int fs;
  final List<double> y;
  int get n => y.length;
  double get dur => n / fs;

  /// Simetrik gauss tümseği.
  void g(double mu, double sigma, double amp) => ag(mu, sigma, sigma, amp);

  /// Asimetrik gauss: sol yarı [sl], sağ yarı [sr] genişliğinde.
  /// Gerçek T dalgası yavaş çıkar, hızlı iner; R dalgası tersi.
  void ag(double mu, double sl, double sr, double amp) {
    final a = max(0, ((mu - 4 * sl) * fs).floor());
    final b = min(n - 1, ((mu + 4 * sr) * fs).ceil());
    for (var i = a; i <= b; i++) {
      final d = i / fs - mu;
      final z = d / (d < 0 ? sl : sr);
      y[i] += amp * exp(-0.5 * z * z);
    }
  }

  void spike(double t, double amp) {
    final i = (t * fs).round();
    if (i >= 0 && i < n) y[i] += amp;
    if (i + 1 >= 0 && i + 1 < n) y[i + 1] -= amp * 0.35;
  }
}

double _vary(Random r, double spread) => 1 + (r.nextDouble() - 0.5) * spread;

/// Hafif çentikli (iki tümsekli) P dalgası. Negatif genlik ters P verir.
void _p(_Buf b, double t, double amp) {
  b.g(t - 0.014, 0.022, amp * 0.62);
  b.g(t + 0.016, 0.020, amp * 0.50);
}

void _qrs(_Buf b, double t, {double r = 1.0, double q = -0.09, double s = -0.2, double w = 1.0}) {
  b.g(t - 0.028 * w, 0.008 * w, q);
  b.ag(t, 0.011 * w, 0.015 * w, r);
  b.ag(t + 0.030 * w, 0.010 * w, 0.014 * w, s);
}

void _t(_Buf b, double t, {double amp = 0.3, double dt = 0.26, double w = 0.055}) {
  b.ag(t + dt, w * 1.25, w * 0.8, amp);
}

void _beat(
  _Buf b,
  Random rnd,
  double t, {
  bool p = true,
  double pr = 0.16,
  double pAmp = 0.14,
  double r = 1.0,
  double tAmp = 0.3,
  double tDt = 0.26,
  double tW = 0.055,
}) {
  final resp = 1 + 0.035 * sin(2 * pi * 0.24 * t);
  final k = _vary(rnd, 0.06) * resp;
  if (p) _p(b, t - pr, pAmp * _vary(rnd, 0.14));
  _qrs(b, t, r: r * k, s: -0.2 * k);
  _t(b, t, amp: tAmp * _vary(rnd, 0.12) * resp, dt: tDt, w: tW);
}

/// Geniş, tuhaf şekilli ventriküler kompleks (T dalgası ters yönde).
void _wide(_Buf b, double t, {double amp = 1.15}) {
  b.ag(t, 0.028, 0.045, amp);
  b.g(t - 0.055, 0.018, -amp * 0.10);
  b.ag(t + 0.125, 0.035, 0.05, -amp * 0.45);
  b.ag(t + 0.36, 0.09, 0.06, -amp * 0.34);
}

void _reg(
  _Buf b,
  Random rnd,
  double rr, {
  double start = 0.55,
  double jit = 0.01,
  bool p = true,
  double pr = 0.16,
  double pAmp = 0.14,
  double r = 1.0,
  double tAmp = 0.3,
  double tDt = 0.26,
  double tW = 0.055,
}) {
  var t = start;
  while (t < b.dur + 0.5) {
    _beat(b, rnd, t, p: p, pr: pr, pAmp: pAmp, r: r, tAmp: tAmp, tDt: tDt, tW: tW);
    t += rr + (rnd.nextDouble() - 0.5) * 2 * jit;
  }
}

/// Pürüzsüz (alçak geçirgen) gürültü: tek tek piksel zıplaması yerine gerçek kas/elektrot titremesi gibi.
void _finish(_Buf b, Random rnd, {double noise = 0.006, double wander = 0.02}) {
  final raw = List<double>.generate(b.n + 4, (_) => rnd.nextDouble() - 0.5);
  final p1 = rnd.nextDouble() * 6.28, p2 = rnd.nextDouble() * 6.28;
  for (var i = 0; i < b.n; i++) {
    final t = i / b.fs;
    final sm = (raw[i] + raw[i + 1] + raw[i + 2] + raw[i + 3]) / 4;
    b.y[i] += wander * (sin(2 * pi * 0.27 * t + p1) + 0.7 * sin(2 * pi * 0.11 * t + p2)) + sm * 2 * noise * 2.2;
  }
}

double _saw(double phase) {
  if (phase < 0.85) return 0.17 - 0.34 * (phase / 0.85);
  return -0.17 + 0.34 * ((phase - 0.85) / 0.15);
}

class Synth {
  Synth._();
  static const fs = 250;
  static final Map<String, EcgSignal> _cache = {};

  /// [seconds] kadar uzun, [seed]'e göre tekrarlanabilir bir şerit üretir.
  static EcgSignal make(String id, {double seconds = 30, int seed = 1}) {
    final key = '$id|$seconds|$seed';
    final hit = _cache[key];
    if (hit != null) return hit;
    if (_cache.length > 120) _cache.clear();
    final sig = _build(id, seconds, seed);
    _cache[key] = sig;
    return sig;
  }

  /// Eğitim şeması için temiz, gürültüsüz tek atım (R tepesi 0,5. saniyede).
  static EcgSignal cleanBeat() {
    final b = _Buf(1.0, fs);
    _p(b, 0.5 - 0.16, 0.14);
    _qrs(b, 0.5);
    _t(b, 0.5, amp: 0.3, dt: 0.26, w: 0.055);
    return EcgSignal(b.y, fs);
  }

  static EcgSignal _build(String id, double seconds, int seed) {
    final h = id.codeUnits.fold<int>(0, (a, c) => (a * 31 + c) & 0x7fffffff);
    final rnd = Random(seed * 7919 + h);
    final b = _Buf(seconds, fs);
    final dur = b.dur;
    var noise = 0.006;
    var wander = 0.02;

    switch (id) {
      case 'nsr':
        _reg(b, rnd, 0.8, jit: 0.014);
        break;
      case 'sinBrady':
        _reg(b, rnd, 1.4, pr: 0.18, tDt: 0.30, tW: 0.06, jit: 0.02);
        break;
      case 'sinTachy':
        _reg(b, rnd, 0.46, pr: 0.12, pAmp: 0.10, tAmp: 0.22, tDt: 0.2, tW: 0.04, jit: 0.006);
        break;
      case 'sinArr':
        {
          var t = 0.55;
          while (t < dur + 0.5) {
            _beat(b, rnd, t);
            t += 0.85 + 0.22 * sin(2 * pi * t / 4.4);
          }
        }
        break;
      case 'pac':
        {
          const dts = [0.82, 0.82, 0.52, 0.92, 0.82, 0.82, 0.82, 0.5, 0.94, 0.82];
          var t = 0.55;
          var i = 0;
          while (t < dur + 0.5) {
            final prem = dts[i % dts.length] < 0.6;
            _beat(b, rnd, t, pr: prem ? 0.12 : 0.16, pAmp: prem ? -0.11 : 0.14, tAmp: prem ? 0.25 : 0.3);
            t += dts[(i + 1) % dts.length] + (rnd.nextDouble() - 0.5) * 0.02;
            i++;
          }
        }
        break;
      case 'mat':
        {
          var t = 0.5;
          const pa = [0.13, -0.10, 0.06];
          const prs = [0.15, 0.11, 0.2];
          while (t < dur + 0.5) {
            final m = rnd.nextInt(3);
            _beat(b, rnd, t, pr: prs[m], pAmp: pa[m], tAmp: 0.22, tDt: 0.2, tW: 0.045);
            t += 0.36 + rnd.nextDouble() * 0.24;
          }
        }
        break;
      case 'af':
        {
          var t = 0.4;
          while (t < dur + 0.5) {
            _beat(b, rnd, t, p: false, tAmp: 0.2, r: 0.85 + rnd.nextDouble() * 0.25);
            t += 0.34 + rnd.nextDouble() * rnd.nextDouble() * 0.9 + rnd.nextDouble() * 0.12;
          }
          final p1 = rnd.nextDouble() * 6.28, p2 = rnd.nextDouble() * 6.28;
          var f1 = 0.0, f2 = 0.0;
          for (var i = 0; i < b.n; i++) {
            final tt = i / fs;
            f1 += 2 * pi * (5.8 + 1.3 * sin(2 * pi * 0.21 * tt + p1)) / fs;
            f2 += 2 * pi * (8.3 + 1.6 * sin(2 * pi * 0.33 * tt + p2)) / fs;
            b.y[i] += 0.045 * sin(f1) * (0.6 + 0.4 * sin(2 * pi * 0.47 * tt + p2)) +
                0.03 * sin(f2) * (0.6 + 0.4 * sin(2 * pi * 0.38 * tt + p1));
          }
        }
        noise = 0.009;
        break;
      case 'flutter':
        {
          for (var i = 0; i < b.n; i++) {
            final tt = i / fs;
            b.y[i] += _saw((tt % 0.2) / 0.2);
          }
          var t = 0.35;
          while (t < dur + 0.5) {
            _qrs(b, t, r: 0.95 * _vary(rnd, 0.06));
            t += 0.8;
          }
        }
        break;
      case 'svt':
        {
          var t = 0.4;
          while (t < dur + 0.5) {
            _beat(b, rnd, t, p: false, tAmp: 0.1, r: 0.85);
            b.g(t + 0.09, 0.04, -0.07);
            t += 0.34 + (rnd.nextDouble() - 0.5) * 0.004;
          }
        }
        break;
      case 'junctional':
        {
          var t = 0.7;
          while (t < dur + 0.5) {
            _qrs(b, t, r: _vary(rnd, 0.06));
            _t(b, t, amp: 0.28, dt: 0.3, w: 0.06);
            b.g(t + 0.13, 0.03, -0.1);
            t += 1.3 + (rnd.nextDouble() - 0.5) * 0.03;
          }
        }
        break;
      case 'pvc':
        {
          const dts = [0.8, 0.8, 0.8, 0.5, 1.1, 0.8, 0.8, 0.8, 0.8, 0.55, 1.05, 0.8];
          const kinds = [0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0];
          var t = 0.55;
          var i = 0;
          while (t < dur + 0.5) {
            if (kinds[i % kinds.length] == 1) {
              _wide(b, t, amp: 1.25);
            } else {
              _beat(b, rnd, t);
            }
            t += dts[(i + 1) % dts.length];
            i++;
          }
        }
        break;
      case 'bigeminy':
        {
          var t = 0.55;
          var i = 0;
          while (t < dur + 0.5) {
            if (i.isOdd) {
              _wide(b, t, amp: 1.25);
              t += 0.88;
            } else {
              _beat(b, rnd, t);
              t += 0.44;
            }
            i++;
          }
        }
        break;
      case 'idio':
        {
          var t = 0.9;
          while (t < dur + 0.5) {
            _wide(b, t, amp: 1.0 * _vary(rnd, 0.06));
            t += 2.0 + (rnd.nextDouble() - 0.5) * 0.08;
          }
        }
        break;
      case 'vt':
        {
          var ph = 0.0;
          for (var i = 0; i < b.n; i++) {
            final tt = i / fs;
            ph += 2 * pi * (2.85 + 0.12 * sin(2 * pi * 0.2 * tt)) / fs;
            b.y[i] = 1.0 * (sin(ph) + 0.3 * sin(2 * ph + 0.6)) * (0.95 + 0.08 * sin(2 * pi * 0.7 * tt));
          }
        }
        break;
      case 'torsades':
        {
          var ph = 0.0;
          for (var i = 0; i < b.n; i++) {
            final tt = i / fs;
            ph += 2 * pi * (3.9 + 0.15 * sin(2 * pi * 0.3 * tt)) / fs;
            b.y[i] = 1.1 * sin(2 * pi * tt / 3.0 + 0.4) * (sin(ph) + 0.18 * sin(2 * ph + 0.5));
          }
        }
        break;
      case 'vf':
        {
          const f = [3.6, 4.8, 6.2, 7.4, 5.5];
          const a = [0.45, 0.35, 0.3, 0.2, 0.3];
          final ph = List<double>.generate(5, (_) => rnd.nextDouble() * 6.28);
          final acc = List<double>.filled(5, 0.0);
          for (var i = 0; i < b.n; i++) {
            final tt = i / fs;
            var v = 0.0;
            for (var k = 0; k < 5; k++) {
              acc[k] += 2 * pi * (f[k] + 0.9 * sin(2 * pi * (0.17 + 0.04 * k) * tt + ph[k])) / fs;
              v += a[k] * sin(acc[k] + ph[k]) * (0.55 + 0.45 * sin(2 * pi * (0.23 + 0.05 * k) * tt + ph[k]));
            }
            b.y[i] = v * 0.85;
          }
        }
        noise = 0.012;
        wander = 0.0;
        break;
      case 'asystole':
        noise = 0.0035;
        wander = 0.035;
        break;
      case 'pea':
        _reg(b, rnd, 1.05, r: 0.62, tAmp: 0.14, pAmp: 0.07, jit: 0.025);
        break;
      case 'av1':
        _reg(b, rnd, 0.85, pr: 0.34, jit: 0.01, pAmp: 0.15);
        break;
      case 'mobitz1':
        {
          const pp = 0.88;
          // Klasik Wenckebach: PR her atımda uzar ama artış giderek küçülür, R-R kısalır.
          const prs = [0.16, 0.26, 0.32];
          var n = 0;
          while (0.45 + n * pp < dur + 0.5) {
            final k = n % 4;
            final tp = 0.45 + n * pp;
            if (k < 3) {
              _beat(b, rnd, tp + prs[k], pr: prs[k]);
            } else {
              _p(b, tp, 0.14);
            }
            n++;
          }
        }
        break;
      case 'mobitz2':
        {
          const pp = 0.85;
          const lens = [3, 4, 3, 3];
          var n = 0;
          var c = 0;
          while (0.45 + n * pp < dur + 0.5) {
            final len = lens[c % lens.length];
            for (var k = 0; k < len; k++) {
              final tp = 0.45 + n * pp;
              n++;
              if (k < len - 1) {
                // PR normal ve sabit: 1. derece blokla karışmasın.
                _beat(b, rnd, tp + 0.18, pr: 0.18);
              } else {
                _p(b, tp, 0.14);
              }
            }
            c++;
          }
        }
        break;
      case 'av3':
        {
          var tp = 0.3;
          while (tp < dur + 0.5) {
            _p(b, tp, 0.15);
            tp += 0.78 + (rnd.nextDouble() - 0.5) * 0.01;
          }
          var tr = 0.9;
          while (tr < dur + 0.5) {
            _qrs(b, tr, r: 0.9 * _vary(rnd, 0.05), w: 2.2);
            _t(b, tr, amp: 0.25, dt: 0.35, w: 0.07);
            tr += 1.75 + (rnd.nextDouble() - 0.5) * 0.04;
          }
        }
        break;
      case 'paced':
        {
          var t = 0.6;
          while (t < dur + 0.5) {
            b.spike(t, 1.0);
            _wide(b, t + 0.06, amp: 0.95 * _vary(rnd, 0.05));
            t += 0.86;
          }
        }
        break;
      default:
        _reg(b, rnd, 0.8);
    }

    _finish(b, rnd, noise: noise, wander: wander);
    return EcgSignal(b.y, fs);
  }
}
