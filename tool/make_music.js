// Rythmo arka plan müziği üretici: ~3 dakikalık, bölümleri birbirinden farklı sakin bir parça.
// Eski müzik 21 sn'lik tek döngüydü ve sürekli tekrar ettiği için rahatsız ediyordu.
//
// Kullanım (lamejs geçici bir klasöre kurulur, repoya girmez):
//   mkdir tmp && cd tmp && npm i lamejs@1.2.1
//   node tool/make_music.js tmp/node_modules/lamejs assets/audio/music.mp3
// Aynı tohumla her seferinde aynı parça çıkar.
'use strict';
const fs = require('fs');
const path = require('path');

const [lameDir, outPath] = process.argv.slice(2);
if (!lameDir || !outPath) {
  console.error('node tool/make_music.js <lamejs klasörü> <çıktı.mp3>');
  process.exit(1);
}
// lamejs 1.2.1'in modül girişi bozuk (MPEGMode tanımsız); paketlenmiş sürüm çalışıyor.
const lamejs = new Function(fs.readFileSync(path.join(lameDir, 'lame.all.js'), 'utf8') + ';return lamejs;')();

const FS = 32000;
const BPM = 84;
const BEAT = 60 / BPM;
const BAR = BEAT * 4;

let seed = 20261030;
const rnd = () => {
  seed = (seed * 1664525 + 1013904223) >>> 0;
  return seed / 4294967296;
};
const pick = (a) => a[Math.floor(rnd() * a.length)];
const hz = (m) => 440 * Math.pow(2, (m - 69) / 12);

// ── Akorlar (fa majör): ses dizilişi + bas ──
const CH = {
  F: { v: [53, 57, 60, 64], b: 41, tones: [65, 69, 72, 76] },
  Am: { v: [55, 57, 60, 64], b: 45, tones: [69, 72, 76, 79] },
  Dm: { v: [53, 57, 60, 62], b: 38, tones: [69, 72, 74, 77] },
  Bb: { v: [53, 57, 58, 62], b: 46, tones: [70, 74, 77, 81] },
  Gm: { v: [53, 55, 58, 62], b: 43, tones: [67, 70, 74, 77] },
  C: { v: [52, 55, 58, 60], b: 48, tones: [67, 72, 76, 79] },
};
const PROG = {
  A: ['F', 'Am', 'Dm', 'Bb'],
  B: ['Gm', 'C', 'Am', 'Dm'],
  C: ['Bb', 'C', 'F', 'Dm'],
  D: ['Bb', 'Am', 'Gm', 'C'],
};
const SCALE = [65, 67, 69, 72, 74, 77, 79, 81]; // fa majör pentatonik + yedili renk

// ── Bölümler: ad, akor dizisi, kaç tur, hangi enstrümanlar ──
const SECTIONS = [
  { prog: 'A', reps: 1, pad: 1, ep: 'arp', bass: 0, mel: 0, hat: 0, kick: 0 },
  { prog: 'A', reps: 2, pad: 0.8, ep: 'comp', bass: 1, mel: 1, hat: 0, kick: 0 },
  { prog: 'B', reps: 2, pad: 0.7, ep: 'comp', bass: 1, mel: 2, hat: 1, kick: 0 },
  { prog: 'A', reps: 2, pad: 0.7, ep: 'comp2', bass: 1, mel: 3, hat: 1, kick: 1 },
  { prog: 'C', reps: 1, pad: 0.8, ep: 'comp', bass: 1, mel: 4, hat: 1, kick: 1 },
  { prog: 'D', reps: 1, pad: 0.8, ep: 'comp', bass: 1, mel: 4, hat: 1, kick: 1 },
  { prog: 'A', reps: 2, pad: 1, ep: 'arp', bass: 0.6, mel: 5, hat: 0, kick: 0 },
  { prog: 'B', reps: 2, pad: 0.7, ep: 'comp2', bass: 1, mel: 2, hat: 1, kick: 1 },
  { prog: 'A', reps: 2, pad: 1, ep: 'arp', bass: 0.6, mel: 0, hat: 0, kick: 0 },
];
const bars = [];
for (const s of SECTIONS) for (let r = 0; r < s.reps; r++) for (const c of PROG[s.prog]) bars.push({ ...s, chord: c, rep: r });

const total = bars.length * BAR + 4;
const N = Math.ceil(total * FS);
const dry = new Float32Array(N); // reverbsiz (bas, davul)
const wet = new Float32Array(N); // reverb'e giden (pad, piyano, melodi)

const add = (buf, t0, len, fn) => {
  const i0 = Math.max(0, Math.floor(t0 * FS));
  const i1 = Math.min(N, Math.floor((t0 + len) * FS));
  for (let i = i0; i < i1; i++) buf[i] += fn(i / FS - t0);
};

// ── Enstrümanlar ──
function pad(t0, len, notes, vol) {
  const att = 1.2, rel = 1.6;
  for (const m of notes) {
    const f = hz(m);
    const det = [0.9977, 1, 1.0023];
    const ph = det.map(() => rnd() * 6.28);
    add(wet, t0, len + rel, (t) => {
      const env = Math.min(1, t / att) * (t > len ? Math.exp(-(t - len) * 3) : 1);
      let v = 0;
      for (let k = 0; k < 3; k++) {
        const w = 2 * Math.PI * f * det[k] * t + ph[k];
        v += Math.sin(w) + 0.22 * Math.sin(2 * w) + 0.07 * Math.sin(3 * w);
      }
      return v * env * vol * 0.018 * (1 + 0.12 * Math.sin(2 * Math.PI * 0.2 * t));
    });
  }
}

function ep(t0, m, vel, len = 1.2) {
  const f = hz(m);
  add(wet, t0, len + 0.3, (t) => {
    const env = Math.min(1, t / 0.006) * Math.exp(-t * 1.7) * (t > len ? Math.exp(-(t - len) * 12) : 1);
    const w = 2 * Math.PI * f * t;
    const v = Math.sin(w + 0.9 * Math.exp(-t * 5) * Math.sin(w)) + 0.18 * Math.sin(2 * w) * Math.exp(-t * 4);
    return v * env * vel * 0.085 * (1 + 0.06 * Math.sin(2 * Math.PI * 4.5 * t));
  });
}

function bell(t0, m, vel) {
  const f = hz(m);
  add(wet, t0, 2.2, (t) => {
    const env = Math.min(1, t / 0.004) * Math.exp(-t * 2.4);
    const w = 2 * Math.PI * f * t;
    return Math.sin(w + 1.1 * Math.exp(-t * 3.5) * Math.sin(3.5 * w)) * env * vel * 0.07;
  });
}

function bass(t0, m, len, vol) {
  const f = hz(m);
  add(dry, t0, len + 0.2, (t) => {
    const env = Math.min(1, t / 0.012) * (0.65 + 0.35 * Math.exp(-t * 4)) * (t > len ? Math.exp(-(t - len) * 18) : 1);
    const w = 2 * Math.PI * f * t;
    return (Math.sin(w) + 0.25 * Math.sin(2 * w)) * env * vol * 0.16;
  });
}

function kick(t0, vol) {
  let ph = 0;
  let last = 0;
  add(dry, t0, 0.35, (t) => {
    const f = 45 + 55 * Math.exp(-t * 25);
    ph += 2 * Math.PI * f * (t - last);
    last = t;
    return Math.sin(ph) * Math.exp(-t * 9) * vol * 0.22;
  });
}

function hat(t0, vol) {
  let prev = 0;
  add(dry, t0, 0.08, (t) => {
    const n = rnd() * 2 - 1;
    const hp = n - prev;
    prev = n;
    return hp * Math.exp(-t * 60) * vol * 0.018;
  });
}

// ── Melodi: her bölüm için tohumlanmış bir motif, ikinci yarıda cevap gibi değişir ──
const RHYTHMS = [
  [0, 2, 3, 6, 8, 11, 12],
  [0, 3, 4, 6, 10, 12],
  [1, 2, 4, 7, 8, 10, 14],
  [0, 2, 4, 5, 8, 12, 13],
  [0, 4, 6, 7, 10, 12],
];
function nearest(list, target) {
  return list.reduce((a, b) => (Math.abs(b - target) < Math.abs(a - target) ? b : a));
}
const motifs = {};
function motif(id) {
  if (motifs[id]) return motifs[id];
  const rh = pick(RHYTHMS);
  const steps = [];
  let cur = pick([69, 72, 74]);
  for (const s of rh) {
    steps.push({ s, d: Math.round((rnd() * 2 - 1) * 2) });
  }
  motifs[id] = { rh, steps, start: cur, shift: id === 3 ? 5 : 0 };
  return motifs[id];
}

function melody(barIdx, b, t0) {
  if (!b.mel) return;
  const mo = motif(b.mel);
  const phraseBar = barIdx % 2; // 2 ölçülük cümle: 16 sekizlik
  const answer = Math.floor(barIdx / 2) % 2 === 1;
  const chord = CH[b.chord];
  let cur = mo.start + mo.shift;
  for (const st of mo.steps) {
    if (Math.floor(st.s / 8) !== phraseBar) {
      cur = nearest(SCALE, cur + st.d * 2);
      continue;
    }
    // Güçlü vuruşlarda akor tonuna otur, aradakilerde dizide adım at.
    const strong = st.s % 4 === 0;
    let target = cur + st.d * 2 + (answer && st.s >= 12 ? -2 : 0);
    cur = strong ? nearest(chord.tones.map((x) => x + mo.shift), target) : nearest(SCALE.map((x) => x + mo.shift), target);
    const swing = st.s % 2 === 1 ? 0.06 * BEAT : 0;
    const t = t0 + (st.s % 8) * (BEAT / 2) + swing;
    if (b.mel === 5) bell(t, cur + 12, 0.55);
    else ep(t, cur, 0.6, 0.5);
  }
}

// ── Düzenleme ──
bars.forEach((b, i) => {
  const t0 = 1 + i * BAR;
  const c = CH[b.chord];
  if (b.pad) pad(t0, BAR, c.v, b.pad);
  if (b.bass) {
    bass(t0, c.b, BEAT * 1.6, b.bass);
    bass(t0 + BEAT * 2, i % 4 === 3 ? c.b + 7 : c.b, BEAT * 1.6, b.bass * 0.85);
  }
  if (b.ep === 'arp') {
    const seq = [0, 1, 2, 3, 2, 1, 2, 3];
    for (let k = 0; k < 8; k++) if (rnd() < 0.8) ep(t0 + k * (BEAT / 2), c.v[seq[k]] + 12, 0.32 + rnd() * 0.08, 0.9);
  } else if (b.ep) {
    const hits = b.ep === 'comp' ? [[0, 0.5], [1.5, 0.35], [3, 0.3]] : [[0, 0.45], [2.5, 0.35]];
    for (const [beat, v] of hits) for (const m of c.v) ep(t0 + beat * BEAT + rnd() * 0.012, m, v * 0.55, 0.9);
  }
  melody(i, b, t0);
  if (b.kick) {
    kick(t0, 1);
    kick(t0 + BEAT * 2.5, 0.6);
  }
  if (b.hat) for (let k = 0; k < 8; k++) hat(t0 + k * (BEAT / 2) + (k % 2 ? 0.06 * BEAT : 0), k % 2 ? 0.6 : 1);
});

// ── Reverb (Schroeder): 4 tarak + 2 tüm geçiren ──
function reverb(x) {
  const combs = [1116, 1188, 1277, 1356].map((d) => Math.round((d * FS) / 44100));
  const out = new Float32Array(N);
  for (const d of combs) {
    const buf = new Float32Array(d);
    let idx = 0, lp = 0;
    for (let i = 0; i < N; i++) {
      const y = buf[idx];
      lp = y * 0.6 + lp * 0.4;
      buf[idx] = x[i] + lp * 0.8;
      idx = (idx + 1) % d;
      out[i] += y * 0.25;
    }
  }
  for (const d of [225, 556].map((d) => Math.round((d * FS) / 44100))) {
    const buf = new Float32Array(d);
    let idx = 0;
    for (let i = 0; i < N; i++) {
      const b = buf[idx];
      const y = -out[i] + b;
      buf[idx] = out[i] + b * 0.5;
      out[i] = y;
      idx = (idx + 1) % d;
    }
  }
  return out;
}
const rv = reverb(wet);

const mix = new Float32Array(N);
let peak = 0;
for (let i = 0; i < N; i++) {
  const t = i / FS;
  // Başta 2 sn içeri, sonda 8 sn dışarı süzülür: parça biter, ardından uygulama sessizlik bırakır.
  const fade = Math.min(1, t / 2) * Math.min(1, Math.max(0, (total - t) / 8));
  const v = Math.tanh((dry[i] + wet[i] * 0.8 + rv[i] * 0.45) * 1.2) * fade;
  mix[i] = v;
  peak = Math.max(peak, Math.abs(v));
}
const pcm = new Int16Array(N);
// Ortalama seviye eski müzikle aynı (~-20 dB RMS): uygulamadaki ses ayarı değişmeden aynı hissettirsin.
const g = (0.47 / peak) * 32767;
for (let i = 0; i < N; i++) pcm[i] = Math.round(mix[i] * g);

const enc = new lamejs.Mp3Encoder(1, FS, 80);
const chunks = [];
for (let i = 0; i < N; i += 1152) chunks.push(Buffer.from(enc.encodeBuffer(pcm.subarray(i, i + 1152))));
chunks.push(Buffer.from(enc.flush()));
fs.writeFileSync(outPath, Buffer.concat(chunks));
console.log(`${outPath}: ${total.toFixed(1)} sn, ${bars.length} ölçü, ${(fs.statSync(outPath).size / 1024).toFixed(0)} KB`);

// İsteğe bağlı: dinlemek için WAV kopyası.
if (process.env.WAV) {
  const h = Buffer.alloc(44);
  h.write('RIFF', 0); h.writeUInt32LE(36 + N * 2, 4); h.write('WAVE', 8); h.write('fmt ', 12);
  h.writeUInt32LE(16, 16); h.writeUInt16LE(1, 20); h.writeUInt16LE(1, 22); h.writeUInt32LE(FS, 24);
  h.writeUInt32LE(FS * 2, 28); h.writeUInt16LE(2, 32); h.writeUInt16LE(16, 34); h.write('data', 36); h.writeUInt32LE(N * 2, 40);
  fs.writeFileSync(process.env.WAV, Buffer.concat([h, Buffer.from(pcm.buffer)]));
}
