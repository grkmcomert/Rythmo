// Tanıtım videosu için özgün, tempolu müzik üretir (telif sorunu yok, tamamen sentez):
//   dart tool/promo_music.dart            -> build/promo_music/music.wav
// 124 BPM, Do-Sol-La minör-Fa akor dizisi, dört vuruşlu kick, klap, hi-hat, ofbeat bas,
// senkoplu akor vuruşları, 16'lık arpej ve kick'e bağlı "pompa" (sidechain).
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const sr = 44100;
const bpm = 124.0;
const beat = 60 / bpm;
const bars = 16;
final step = beat / 4; // 16'lık nota süresi
final rnd = Random(7);

double hz(int midi) => 440 * pow(2, (midi - 69) / 12).toDouble();

late Float64List kickBus, drumBus, bassBus, chordBus, arpBus, padBus, fxBus;
late Float64List duck;
int idx(double t) => (t * sr).round();

void add(Float64List b, int start, int i, double v) {
  final k = start + i;
  if (k >= 0 && k < b.length) b[k] += v;
}

void kick(double t, double amp) {
  final s = idx(t), len = (0.34 * sr).toInt();
  var ph = 0.0;
  for (var i = 0; i < len; i++) {
    final tt = i / sr;
    final f = 46 + 110 * exp(-tt / 0.028);
    ph += 2 * pi * f / sr;
    final env = exp(-tt / 0.16);
    add(kickBus, s, i, amp * sin(ph) * env + (i < 40 ? amp * 0.5 * (1 - i / 40) : 0));
  }
}

void clap(double t, double amp) {
  final s = idx(t), len = (0.28 * sr).toInt();
  var prev = 0.0;
  for (var i = 0; i < len; i++) {
    final tt = i / sr;
    final n = rnd.nextDouble() * 2 - 1;
    final hp = n - 0.7 * prev;
    prev = n;
    // Üç kısa vuruş + kuyruk.
    var env = 0.0;
    for (final o in const [0.0, 0.011, 0.022]) {
      if (tt >= o) env += exp(-(tt - o) / 0.012) * 0.6;
    }
    env += exp(-tt / 0.07) * 0.5;
    add(drumBus, s, i, amp * hp * env * 0.55);
  }
}

void hat(double t, double amp, {double decay = 0.025}) {
  final s = idx(t), len = (decay * 8 * sr).toInt().clamp(200, 20000);
  var prev = 0.0;
  for (var i = 0; i < len; i++) {
    final tt = i / sr;
    final n = rnd.nextDouble() * 2 - 1;
    final hp = n - 0.9 * prev;
    prev = n;
    add(drumBus, s, i, amp * hp * exp(-tt / decay) * 0.5);
  }
}

void crash(double t, double amp, double len) {
  final s = idx(t), n = (len * sr).toInt();
  var prev = 0.0;
  for (var i = 0; i < n; i++) {
    final tt = i / sr;
    final x = rnd.nextDouble() * 2 - 1;
    final hp = x - 0.8 * prev;
    prev = x;
    add(fxBus, s, i, amp * hp * exp(-tt / (len / 4)) * 0.5);
  }
}

/// Kırpılmış testere dalgası (toplamsal, band sınırlı), gövde kesimi için harmonik sayısı sınırlı.
void saw(Float64List b, double t, double dur, double freq, double amp, {int harm = 8, double decay = 0.2, double attack = 0.004, double detune = 0.0}) {
  final s = idx(t), n = (dur * sr).toInt();
  final f2 = freq * (1 + detune);
  for (var i = 0; i < n; i++) {
    final tt = i / sr;
    final env = (tt < attack ? tt / attack : 1.0) * exp(-tt / decay) * (i > n - 300 ? (n - i) / 300 : 1.0);
    var v = 0.0;
    for (var h = 1; h <= harm; h++) {
      if (freq * h > 9000) break;
      v += sin(2 * pi * freq * h * tt) / h;
      if (detune != 0) v += sin(2 * pi * f2 * h * tt) / h;
    }
    add(b, s, i, amp * v * env * (detune != 0 ? 0.5 : 1));
  }
}

void pluck(Float64List b, double t, double dur, double freq, double amp, {double decay = 0.11}) {
  final s = idx(t), n = (dur * sr).toInt();
  for (var i = 0; i < n; i++) {
    final tt = i / sr;
    final env = exp(-tt / decay) * (i > n - 200 ? (n - i) / 200 : 1.0);
    final v = sin(2 * pi * freq * tt) * 0.8 + sin(2 * pi * freq * 2 * tt) * 0.25 * exp(-tt / 0.05) + sin(2 * pi * freq * 3 * tt) * 0.1 * exp(-tt / 0.03);
    add(b, s, i, amp * v * env);
  }
}

void main() {
  final total = bars * 4 * beat + 1.6;
  final n = (total * sr).ceil();
  kickBus = Float64List(n);
  drumBus = Float64List(n);
  bassBus = Float64List(n);
  chordBus = Float64List(n);
  arpBus = Float64List(n);
  padBus = Float64List(n);
  fxBus = Float64List(n);
  duck = Float64List(n)..fillRange(0, n, 1.0);

  const roots = [48, 43, 45, 41]; // Do, Sol, La, Fa (bas oktavı için -12 uygulanır)
  const chords = [
    [60, 64, 67],
    [59, 62, 67],
    [60, 64, 69],
    [60, 65, 69],
  ];

  for (var bar = 0; bar < bars; bar++) {
    final c = bar % 4;
    final t0 = bar * 4 * beat;
    final full = bar >= 2; // ilk iki ölçü yükseliş: kick, hat, bas, hafif arpej

    // Kick: her vuruş. Son ölçüde son vuruşta boşluk bırakma yok, net bir bitiş için.
    for (var b = 0; b < 4; b++) {
      kick(t0 + b * beat, 0.95);
    }
    // Klap: 2 ve 4. vuruş.
    if (full) {
      clap(t0 + 1 * beat, 0.8);
      clap(t0 + 3 * beat, 0.8);
    }
    // Hi-hat: ofbeat açık, 16'lıklarda kapalı.
    for (var s = 0; s < 16; s++) {
      final tt = t0 + s * step;
      if (s % 4 == 2) {
        hat(tt, 0.55, decay: 0.07);
      } else if (full && s % 2 == 1) {
        hat(tt, 0.2);
      } else if (s % 4 == 0) {
        hat(tt, 0.12);
      }
    }
    // Fill: 8. ölçünün son vuruşunda klap yuvarlanması, 4. vuruş 16'lıkları.
    if (bar == 7) {
      for (var s = 12; s < 16; s++) {
        clap(t0 + s * step, 0.35 + (s - 12) * 0.2);
      }
    }
    // Bas: ofbeat 8'likler (kick'in arasında).
    for (var b = 0; b < 4; b++) {
      final tt = t0 + b * beat + beat / 2;
      final note = roots[c] - 12 + (b == 3 && bar % 2 == 1 ? 7 : 0);
      saw(bassBus, tt, beat * 0.42, hz(note), 0.42, harm: 6, decay: 0.16, detune: 0.004);
    }
    // Akor vuruşları: senkoplu (16'lık adımlar 3, 6, 11, 14).
    if (full) {
      for (final s in const [3, 6, 11, 14]) {
        for (final m in chords[c]) {
          saw(chordBus, t0 + s * step, step * 1.6, hz(m), 0.1, harm: 7, decay: 0.09, detune: 0.006);
        }
      }
    }
    // Pad: yumuşak, uzun.
    for (final m in chords[c]) {
      saw(padBus, t0, 4 * beat, hz(m - 12), 0.045, harm: 4, decay: 3.0, attack: 0.25, detune: 0.003);
    }
    // Arpej: 16'lık, akor sesleri + üst oktav.
    final tones = chords[c];
    const pat = [0, 1, 2, 1, 0, 1, 2, 1, 2, 1, 0, 1, 2, 1, 0, 1];
    for (var s = 0; s < 16; s++) {
      final m = tones[pat[s]] + 12 + (s % 8 == 7 ? 12 : 0);
      final amp = full ? 0.15 : 0.07;
      pluck(arpBus, t0 + s * step, step * 1.5, hz(m), amp);
    }
  }
  // Giriş ve bitiş darbeleri.
  crash(0.0, 0.5, 1.6);
  crash(8 * 4 * beat, 0.45, 1.5);
  crash(bars * 4 * beat, 0.6, 1.5);
  kick(bars * 4 * beat, 1.0);

  // Sidechain: her kick'te müzik kısa süre kısılır.
  for (var bar = 0; bar < bars; bar++) {
    for (var b = 0; b < 4; b++) {
      final s = idx(bar * 4 * beat + b * beat), len = (0.28 * sr).toInt();
      for (var i = 0; i < len && s + i < n; i++) {
        final g = 1 - 0.72 * exp(-i / sr / 0.075);
        if (g < duck[s + i]) duck[s + i] = g;
      }
    }
  }

  // Karıştırma: sol/sağ, arpej için ping-pong gecikme.
  final left = Float64List(n), right = Float64List(n);
  final dl = idx(step * 3), dr = idx(step * 2);
  for (var i = 0; i < n; i++) {
    final d = duck[i];
    final mid = kickBus[i] * 1.0 + drumBus[i] * 0.8 + fxBus[i] + (bassBus[i] + chordBus[i] + padBus[i] + arpBus[i]) * d;
    var l = mid, r = mid;
    if (i >= dl) l += arpBus[i - dl] * 0.35 * d;
    if (i >= dr) r += arpBus[i - dr] * 0.35 * d;
    // Akor ve pad hafif geniş: küçük kanal farkı.
    l += chordBus[i] * 0.12 * d;
    r -= chordBus[i] * 0.12 * d;
    left[i] = l;
    right[i] = r;
  }
  // Yumuşak sınırlayıcı + normalizasyon.
  var peak = 0.0;
  for (var i = 0; i < n; i++) {
    left[i] = (left[i] * 1.05).clamp(-3, 3);
    right[i] = (right[i] * 1.05).clamp(-3, 3);
    left[i] = _tanh(left[i]);
    right[i] = _tanh(right[i]);
    peak = max(peak, max(left[i].abs(), right[i].abs()));
  }
  final gain = 0.89 / peak;

  final data = ByteData(44 + n * 4);
  void s4(int o, String s) {
    for (var i = 0; i < 4; i++) {
      data.setUint8(o + i, s.codeUnitAt(i));
    }
  }

  s4(0, 'RIFF');
  data.setUint32(4, 36 + n * 4, Endian.little);
  s4(8, 'WAVE');
  s4(12, 'fmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little);
  data.setUint16(22, 2, Endian.little);
  data.setUint32(24, sr, Endian.little);
  data.setUint32(28, sr * 4, Endian.little);
  data.setUint16(32, 4, Endian.little);
  data.setUint16(34, 16, Endian.little);
  s4(36, 'data');
  data.setUint32(40, n * 4, Endian.little);
  for (var i = 0; i < n; i++) {
    data.setInt16(44 + i * 4, (left[i] * gain * 32767).round().clamp(-32768, 32767), Endian.little);
    data.setInt16(46 + i * 4, (right[i] * gain * 32767).round().clamp(-32768, 32767), Endian.little);
  }
  final out = File('build/promo_music/music.wav')..createSync(recursive: true);
  out.writeAsBytesSync(data.buffer.asUint8List());
  stdout.writeln('müzik: ${total.toStringAsFixed(1)} sn, ${(out.lengthSync() / 1048576).toStringAsFixed(1)} MB');
}

double _tanh(double x) {
  final e = exp(2 * x);
  return (e - 1) / (e + 1);
}
