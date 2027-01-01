// Fabrique tous les sons du jeu, sans fichier extérieur. node outils/sons.js
const fs = require('fs'), path = require('path'), D = path.join(__dirname, '../assets/sons'), F = 22050;
fs.mkdirSync(D, { recursive: true });
const wav = (nom, d) => { const b = Buffer.alloc(44 + d.length * 2); b.write('RIFF'); b.writeUInt32LE(36 + d.length * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(F, 24); b.writeUInt32LE(F * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(d.length * 2, 40); d.forEach((v, i) => b.writeInt16LE(Math.max(-1, Math.min(1, v)) * 32000 | 0, 44 + i * 2)); fs.writeFileSync(path.join(D, nom + '.wav'), b); };
const hz = n => 440 * 2 ** ((n - 69) / 12);
// une note : triangle doux + octave, attaque courte, chute exponentielle
const note = (d, t0, n, dur, vol, forme = 'tri') => { for (let i = 0; i < dur * F; i++) { const k = (t0 * F | 0) + i; if (k >= d.length) break; const t = i / F, p = t * hz(n) % 1, tri = 4 * Math.abs(p - .5) - 1, s = forme === 'tri' ? tri : forme === 'sin' ? Math.sin(t * hz(n) * 6.283) : p < .25 ? .6 : -.6; d[k] += s * vol * Math.min(1, t * 120) * Math.exp(-t * 4.2 / dur) * Math.min(1, (dur - t) * 60); } };
// bruit : 3 millisecondes de montée, sinon le haut-parleur fait un « clic »
const bruit = (d, t0, dur, vol, g) => { let v = 0, s = g; for (let i = 0; i < dur * F; i++) { s = s * 16807 % 2147483647; v += ((s / 1073741823 - 1) - v) * .35; d[(t0 * F | 0) + i] += v * vol * Math.min(1, i / F / .003) * Math.exp(-i / F * 7 / dur); } };
const son = (nom, dur, f) => { const d = new Array(dur * F | 0).fill(0); f(d); wav(nom, d); };
son('clic', .07, d => note(d, 0, 84, .06, .35));
son('ouvre', .2, d => { note(d, 0, 72, .1, .25); note(d, .05, 79, .14, .25); });
son('ferme', .16, d => { note(d, 0, 76, .08, .2); note(d, .04, 69, .11, .2); });
son('pose', .18, d => { bruit(d, 0, .1, .9, 11); note(d, 0, 45, .16, .5, 'sin'); });
son('pas', .06, d => { bruit(d, 0, .05, .5, 23); note(d, 0, 50, .05, .2, 'sin'); });
son('piece', .4, d => { note(d, 0, 83, .09, .3, 'car'); note(d, .07, 88, .32, .3, 'car'); });
son('bien', .45, d => [72, 76, 79].forEach((n, i) => note(d, i * .07, n, .28, .25)));
son('perdu', .4, d => { note(d, 0, 64, .18, .25); note(d, .13, 60, .26, .25); });
son('message', .4, d => { note(d, 0, 79, .14, .28); note(d, .12, 84, .26, .28); });
son('nuit', 1.1, d => [76, 72, 67, 64].forEach((n, i) => note(d, i * .17, n, .5, .2, 'sin')));
son('matin', .9, d => [64, 67, 72, 76].forEach((n, i) => note(d, i * .12, n, .45, .2)));
// Musique : 16 mesures, accords doux et petite mélodie ; la fin rejoint le début
const T = 60 / 76, MES = T * 4, N = 16, m = new Array(N * MES * F | 0).fill(0);
const acc = [[48, 64, 67, 71], [45, 60, 64, 67], [41, 60, 65, 69], [43, 59, 62, 67], [40, 59, 64, 67], [45, 60, 64, 69], [50, 57, 62, 65], [43, 59, 65, 67]];
const mel = [76, 0, 79, 0, 83, 79, 0, 76, 72, 0, 76, 74, 72, 0, 0, 0, 69, 0, 72, 0, 77, 76, 0, 72, 74, 0, 0, 71, 74, 0, 0, 0, 76, 0, 0, 79, 83, 0, 84, 83, 81, 0, 76, 0, 72, 0, 0, 0, 74, 0, 77, 0, 81, 79, 77, 0, 74, 0, 71, 0, 67, 0, 0, 0];
for (let b = 0; b < N; b++) { const a = acc[b % 8], t = b * MES; note(m, t, a[0], MES * .9, .2, 'sin'); note(m, t + T * 2, a[0] + 7, MES * .45, .1, 'sin'); [1, 2, 3, 2].forEach((k, i) => note(m, t + i * T + T * .5, a[k], T * 1.4, .07)); if (b % 8 < 8 && !(b >= 8 && b < 10)) for (let i = 0; i < 8; i++) { const n = mel[(b % 8) * 8 + i]; if (n) note(m, t + i * T / 2, n - (b >= 8 ? 12 : 0), T * 1.2, .085); } }
wav('musique', m);
console.log(fs.readdirSync(D).filter(f => f.endsWith('.wav')).map(f => f + ' ' + (fs.statSync(path.join(D, f)).size / 1024 | 0) + 'k').join(', '));
