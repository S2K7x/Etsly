// Fabrique toutes les images du jeu. Usage : node outils/pixel/dessine.js
const fs = require('fs'), path = require('path'), E = require('./moteur'), K = require('./meubles');
const { M, B, S, C, doux, feuilles, pieds, poignee, ecran, ordi, chat, BOIS, BOIS2, NOIR, CREME, METAL } = K;
const A = path.join(__dirname, '../../assets'), X = 104, Y = 88, HM = 50, OX = 94, OY = 56, LW = 204, LH = 158;
fs.mkdirSync(A, { recursive: true });

// --- Meubles ---
const list = [], infos = {};
for (const [id, m] of Object.entries(M)) {
  infos[id] = { cases: m.cases, type: m.type, teintes: m.teintes.length };
  m.teintes.forEach((c, t) => (m.type === 'mur' ? [0, 3] : [0, 1, 2, 3]).forEach(r =>
    list.push({ nom: `${id}:${r}:${t}`, im: E.meuble({ taille: [m.cases[0] * 8, m.cases[1] * 8], pieces: m.f(c) }, r) })));
}
const pl = E.planche(list);
E.png(pl, path.join(A, 'meubles.png'));

// --- Pièce : sols, murs, fenêtre, porte ---
const boite = (x0, x1, y0, y1, z0, z1, c, T) => ({ k: 'b', a: x0, b: y0, c: z0, e: x1 - x0, f: y1 - y0, g: z1 - z0, col: E.rgb(c), T, o: 0 });
const SOLS = {
  parquet: (x, y) => { const l = y / 8 | 0; return y % 8 < 1 || Math.abs((x + l * 17) % 36) < 1 ? '#99582f' : l % 2 ? '#c27a45' : '#bb7340'; },
  clair: (x, y) => { const l = y / 8 | 0; return y % 8 < 1 || Math.abs((x + l * 23) % 40) < 1 ? '#c9a06a' : l % 2 ? '#ecca92' : '#e5c188'; },
  damier: (x, y) => ((x / 8 | 0) + (y / 8 | 0)) % 2 ? '#4a4362' : '#e9e2f0',
  carrelage: (x, y) => x % 16 < 1 || y % 16 < 1 ? '#8fb0bd' : ((x / 16 | 0) + (y / 16 | 0)) % 2 ? '#cfe6ea' : '#c0dce2',
  beton: (x, y) => x % 26 < 1 || y % 22 < 1 ? '#77718a' : ((x * 13 + y * 29 | 0) % 41) < 2 ? '#a7a1b8' : '#938da6',
  moquette: (x, y) => ((x | 0) + (y | 0)) % 4 === 0 ? '#6f8fc0' : '#6484b5',
};
const MURS = { creme: '#ead9b5', soleil: '#f2b84b', canard: '#4fb3a9', corail: '#ee8068', lilas: '#a795dc', sapin: '#57826b', ciel: '#86bde6', gris: '#a9a5b8' };
const FEN = [47, 75], PORTE = [80, 96];
const murs = (c, parties) => [
  parties.includes('g') && boite(-4, 0, -4, Y, -5, HM, c, (f, x, y, z) => { z -= 5; y -= 4; return f !== 'x' ? (f === 't' ? '#4a3a5c' : '#5b4a6e') : z < 4 || z > HM - 2 ? '#fff0d8' : null; }),
  parties.includes('d') && boite(0, X, -4, 0, -5, HM, c, (f, x, y, z) => { z -= 5; return f !== 'y' ? (f === 't' ? '#4a3a5c' : '#5b4a6e') : z < 4 || z > HM - 2 ? '#fff0d8' : null; })].filter(Boolean);
const sol = t => boite(0, X, 0, Y, -5, 0, '#6e4a3c', (f, x, y) => f === 't' ? t(x, y) : '#6e4a3c');
const lieu = (l, n) => ({ nom: n, im: E.rendu(LW, LH, OX, OY, l) });
const pieces = [];
for (const k in SOLS) pieces.push(lieu([sol(SOLS[k])], 'sol:' + k));
for (const k in MURS) { pieces.push(lieu(murs(MURS[k], 'g'), 'murg:' + k)); pieces.push(lieu(murs(MURS[k], 'd'), 'murd:' + k)); }
const ciels = { matin: ['#ffd9a8', '#8fd67a', '#fff3c4'], jour: ['#8fd8ff', '#8fd67a', '#ffffff'], soir: ['#ff9e7a', '#6a8a6a', '#ffd88a'], nuit: ['#2a2a5c', '#2f4a4a', '#fff3c4'] };
for (const [k, [ciel, herbe, astre]] of Object.entries(ciels)) pieces.push(lieu([boite(-1, .2, FEN[0], FEN[1], 17, 43, '#fff3dc', (f, x, y, z) => { const e = Math.min(y, FEN[1] - FEN[0] - y, z, 26 - z); return f !== 'x' ? '#fff3dc' : e < 2 || Math.abs(y - 14) < 1 || Math.abs(z - 13) < .8 ? '#fff3dc' : z < 7 ? herbe : Math.hypot((y - 8) / (k === 'jour' ? 1.8 : 1), z - 19) < 2.8 ? astre : k === 'nuit' && ((y * 7 | 0) + (z * 5 | 0)) % 23 === 0 ? '#ffffff' : ciel; })], 'fen:' + k));
pieces.push(lieu([boite(PORTE[0], PORTE[1], -1, .2, 0, 36, '#8a5a3c', (f, x, y, z) => f !== 'y' ? '#5c3a2a' : Math.min(x, 16 - x, 36 - z) < 1.4 ? '#fff0d8' : Math.hypot(x - 12.6, z - 17) < 1.1 ? '#ffd23f' : (x > 3.5 && x < 12.5 && ((z > 20 && z < 31) || (z > 4 && z < 14)) && Math.min(x - 3.5, 12.5 - x) < .9) ? '#6e4630' : null)], 'porte'));
// lumière de la fenêtre au sol, posée en transparence par le jeu
pieces.push(lieu([boite(0, X, 0, Y, -5, 0, '#ffe9b0', (f, x, y) => f === 't' && x < 36 && y > FEN[0] - 24 + x * .5 && y < FEN[1] - 24 + x * .5 && Math.abs(y - FEN[0] + 10 - x * .5) > 1.2 ? '#ffe9b0' : 'vide')], 'lumiere'));
// rogne chaque image et garde son décalage
for (const p of pieces) { const im = p.im; let a = LW, b = LH, c = 0, d = 0; im.px.forEach((v, i) => { if (v) { const x = i % LW, y = i / LW | 0; a = Math.min(a, x); c = Math.max(c, x); b = Math.min(b, y); d = Math.max(d, y); } }); const px = []; for (let y = b; y <= d; y++) for (let x = a; x <= c; x++) px.push(im.px[y * LW + x]); p.im = { W: c - a + 1, H: d - b + 1, px, dx: a, dy: b }; }
const pp = E.planche(pieces); E.png(pp, path.join(A, 'piece.png'));

// --- Lieux de travail : une image entière par métier ---
let o = 1;
const pose = (m, cx, cy, r = 0, t = 0) => E.formes({ taille: [m.cases[0] * 8, m.cases[1] * 8], pieces: m.f(m.teintes[t]) }, cx * 8, cy * 8, r, o++);
const libre = (w, d, pieces) => ({ cases: [w, d], teintes: ['#fff'], f: () => pieces });
const hotte = libre(5, 2, [B(0, 0, 0, 40, 15, 14, '#aeb8c4', (f, x, y, z) => f === 'a' && z > 3 && z < 11 && x % 13 > 2 && x % 13 < 11 ? (z < 6 ? '#ff9a3d' : '#2c2640') : null), B(2, 2, 14, 36, 11, 1, NOIR), C(9, 7, 15, 4, 4.3, 6, METAL), C(21, 7, 15, 4.6, 5, 2, '#5d6283'), C(32, 7, 15, 3.6, 3.8, 5, '#e4574f'), B(3, 0, 34, 34, 11, 7, '#c9d3dc'), B(13, 0, 41, 14, 8, 8, '#aeb8c4')]);
const plan = libre(5, 2, [B(1, 1, 0, 38, 14, 12, '#dfe6ec'), B(0, 0, 12, 40, 16, 2, '#f4f7fa'), B(5, 4, 14, 12, 8, 1, '#c8793c'), S(9, 8, 16, 2, 2, 1.8, '#e4574f'), S(13, 8, 16, 2, 2, 1.8, '#5cc04f'), C(28, 8, 14, 4, 5, 3, '#ffffff'), ...feuilles(28, 8, 17, 8, 3.4, 2, 1.8)]);
const comptoir = libre(5, 2, [B(0, 0, 0, 40, 14, 14, '#57b894', (f, x, y, z) => f === 'a' && z > 11 ? '#fff0d8' : null), B(0, 0, 14, 40, 16, 2, BOIS), B(5, 4, 16, 9, 7, 6, NOIR, ecran(1, 8, 1, 5, () => '#57c7ff')), B(24, 5, 16, 9, 6, 7, '#ffd88a')]);
const rayon = c => libre(1, 5, [B(0, 0, 0, 8, 40, 30, '#fff0d8', null), ...[2, 11, 20].flatMap((z, i) => [0, 1, 2, 3].map(j => B(8, 2 + j * 9.5, z, 1.5, 7, 6, [c, '#3fa9ff', '#ffd23f', '#57b894'][(i + j) % 4])))]);
const consult = libre(4, 2, [B(13, 5, 0, 6, 6, 11, METAL), B(0, 0, 11, 32, 15, 2, '#c9d3dc'), B(2, 2, 13, 28, 11, 1, '#8fd8ff'), ...chat(15, 7, 14, '#ffb870')]);
const cage = libre(2, 2, [B(0, 0, 0, 16, 15, 13, '#dfe6ec', (f, x, y, z) => f === 'a' ? (x % 2.5 < 1 ? '#7f8b9a' : '#4a4362') : null), B(0, 0, 13, 16, 15, 13, '#dfe6ec', (f, x, y, z) => f === 'a' ? (x % 2.5 < 1 ? '#7f8b9a' : '#4a4362') : null)]);
const serveur = libre(2, 2, [B(0, 0, 0, 16, 15, 38, '#3a3350', (f, x, y, z) => f === 'a' ? (z % 6 < 1 ? '#211c33' : z % 6 > 2.4 && z % 6 < 4 && (x * .7 | 0) % 3 === 0 ? ['#5cff8a', '#57c7ff', '#ffd23f'][(z / 6 | 0) % 3] : null) : null)]);
const poste = libre(4, 2, [B(1, 1, 0, 2, 13, 12, NOIR), B(29, 1, 0, 2, 13, 12, NOIR), B(0, 0, 12, 32, 16, 2, '#e8dcc4'), B(3, 4, 14, 12, 1.5, 11, '#2c2640', ecran(1, 11, 2, 10, (x, z) => (z | 0) % 2 ? '#2c2640' : x < 3 + (z * 7 | 0) % 7 ? '#5cff8a' : '#2c2640')), B(17, 4, 14, 12, 1.5, 11, '#2c2640', ecran(1, 11, 2, 10, (x, z) => z < 3 + Math.abs(Math.sin(x)) * 5 ? '#57c7ff' : '#3a3350')), B(6, 9, 14, 12, 4, 1, '#aab2c5')]);
const pied = libre(5, 1, [...M.velo.f('#ffd23f').map(p => { const q = [...p]; q[3] += 12; return q; }), B(14, 3, 0, 2, 2, 17, METAL), B(10, 1, 0, 10, 6, 1.5, NOIR)]);
const LIEUX = {
  cuisine: [SOLS.damier, '#e9e2f0', () => [...pose(hotte, 1, 0), ...pose(M.frigo, 7, 0), ...pose(plan, 4, 5), ...pose(M.cuisine, 0, 4, 3, 2), ...pose(M.grande_plante, 11, 9)]],
  velo: [SOLS.beton, '#f2b84b', () => [...pose(M.etabli, 1, 0), ...pose(M.etabli, 6, 0, 0, 1), ...pose(pied, 3, 5), ...pose(M.velo, 0, 3, 3, 1), ...pose(M.cartons, 10, 8), ...pose(M.velo, 11, 2, 3, 2)]],
  animaux: [SOLS.carrelage, '#57b894', () => [...pose(cage, 0, 0), ...pose(cage, 2, 0), ...pose(M.armoire, 5, 0, 0, 1), ...pose(consult, 4, 4), ...pose(M.chat, 1, 8, 0, 1), ...pose(M.plante, 0, 5), ...pose(M.chaise, 10, 8, 3)]],
  cyber: [SOLS.moquette, '#4a4a7a', () => [...pose(serveur, 0, 0), ...pose(serveur, 2, 0), ...pose(serveur, 4, 0), ...pose(poste, 3, 4), ...pose(M.chaise, 4, 7, 2), ...pose(poste, 0, 6, 3), ...pose(M.cafe, 7, 0), ...pose(M.grande_plante, 11, 9)]],
  boutique: [SOLS.clair, '#ee8068', () => [...pose(rayon('#e4574f'), 0, 0), ...pose(rayon('#ff7aa8'), 0, 5), ...pose(M.biblio, 2, 0), ...pose(M.commode, 6, 0), ...pose(comptoir, 5, 6), ...pose(M.plante, 12, 9), ...pose(M.cartons, 4, 3)]],
};
const lieux = Object.entries(LIEUX).map(([k, [s, c, f]]) => { o = 1; const im = E.rendu(LW, LH, OX, OY, [sol(s), ...murs(c, 'gd'), ...f()]); return { nom: k, im }; });
const lp = E.planche(lieux, 620); E.png(lp, path.join(A, 'lieux.png'));

// --- Icônes 12 × 12 ---
const P = { k: '#2c2640', w: '#ffffff', y: '#ffd23f', o: '#e08a1f', r: '#e4574f', R: '#a83352', g: '#5cc04f', G: '#2f7a3a', b: '#57c7ff', B: '#2a63c9', v: '#8a7bff', V: '#4a3fb0', p: '#ff7aa8', n: '#c8793c', N: '#7d4526', c: '#f4ead8', s: '#c9d3dc', S: '#7f84a6' };
const I = {
  argent: ['....kkkk....', '..kkyyyykk..', '.kyyyyyyyok.', '.kyyykkyyok.', 'kyyykyyyyyok', 'kyyykkkyyyok', 'kyyyyyykyyok', 'kyyykkkyyyok', '.kyyykyyyok.', '.kyyyyyyook.', '..kkooookk..', '....kkkk....'],
  energie: ['......kkkk..', '.....kyyyk..', '....kyyyk...', '...kyyyk....', '..kyyykkkk..', '.kyyyyyyyk..', '.kkkkyyyk...', '...kyyyk....', '..kyyok.....', '..kyok......', '.kok........', '.kk.........'],
  moral: ['...kkkkkk...', '..kyyyyyyk..', '.kyyyyyyyyk.', 'kyyyyyyyyyyk', 'kyykyyyykyyk', 'kyykyyyykyyk', 'kyyyyyyyyyyk', 'kykyyyyyykyk', 'kyykkkkkkyok', '.kyyyyyyyok.', '..kooooook..', '...kkkkkk...'],
  proches: ['............', '..kkk..kkk..', '.krrrkkrrrk.', 'krwrrrrrrrRk', 'krwrrrrrrrRk', 'krrrrrrrrrRk', '.krrrrrrrRk.', '..krrrrrRk..', '...krrrRk...', '....krRk....', '.....kk.....', '............'],
  telephone: ['..kkkkkkkk..', '..kSSSSSSk..', '..kbbbbbbk..', '..kbwbbbbk..', '..kwbbbbbk..', '..kbbbbbbk..', '..kbbbbbbk..', '..kbbbbbbk..', '..kbbbbbbk..', '..kSSSSSSk..', '..kSSkkSSk..', '..kkkkkkkk..'],
  courrier: ['............', '............', 'kkkkkkkkkkkk', 'kkwwwwwwwwkk', 'kwkwwwwwwkwk', 'kwwkwwwwkwwk', 'kwwwkwwkwwwk', 'kwwkwkkwkwwk', 'kwkwwwwwwkwk', 'kkssssssssAk'.replace('A', 'k'), 'kkkkkkkkkkkk', '............'],
  decorer: ['.........kk.', '........knnk', '.......knnk.', '......knnk..', '.....ksnk...', '....kssk....', '...kpsk.....', '..kpppk.....', '.kpppk......', '.kppk.......', 'kkkk........', '............'],
  carnet: ['.kkkkkkkkk..', '.kVvvvvvvvk.', '.kVvwwwwvvk.', '.kVvvvvvvvk.', '.kVvwwwvvvk.', '.kVvvvvvvvk.', '.kVvvvvvvvk.', '.kVvvvvvvvk.', '.kVkkkkkkkk.', '.kkwwwwwwwk.', '..kkkkkkkkk.', '............'],
  reve: ['.....kk.....', '.....kk.....', '....kyyk....', '....kyyk....', 'kkkkyyyykkkk', 'kyyyyyyyyyok', '.kyyyyyyyok.', '..kyyyyyok..', '..kyyyyyok..', '.kyyykkyyok.', '.kyykk.kkok.', '.kkk.....kk.'],
  reglages: ['.....kk.....', '.kk.kssk.kk.', 'ksskkssskssk', '.kssssssssk.', '..ksskkssk..', 'kkssk..ksskk', 'kkssk..ksskk', '..ksskkssk..', '.kssssssssk.', 'ksskkssskssk', '.kk.kssk.kk.', '.....kk.....'],
  travail: ['............', '....kkkk....', '...kk..kk...', 'kkkkkkkkkkkk', 'knnnnnnnnnnk', 'knnnnnnnnnnk', 'kNNNNyyNNNNk', 'kkkkkyykkkkk', 'knnnnnnnnnnk', 'knnnnnnnnnNk', 'kkkkkkkkkkkk', '............'],
  manger: ['............', '...kk.kk....', '....kk.kk...', '...kk.kk....', '............', 'kkkkkkkkkkkk', 'krrcrrcrrrrk', '.kwwwwwwwwk.', '.kwwwwwwwsk.', '..kwwwwwsk..', '...kkkkkk...', '............'],
  dormir: ['....kkkk....', '..kkyyk.....', '.kyyyk......', '.kyyk...kkk.', 'kyyyk.....k.', 'kyyyk....k..', 'kyyyyk..kkk.', 'kyyyyyk...k.', '.kyyyyykkkk.', '.koyyyyyyok.', '..kkoooook..', '....kkkkk...'],
  apprendre: ['............', '.....kk.....', '...kkVVkk...', '.kkVVVVVVkk.', 'kVVVVVVVVVVk', '.kkVVVVVVkk.', '.yk.VVVV.k..'.replace(/\.V/, 'kV').replace(/V\./, 'Vk'), '.y.kkkkkk...', '.y.kvvvvk...', 'yyy.kkkk....', '.y..........', '............'],
  sortir: ['............', '....kkkk....', '..kkggggkk..', '.kgGgggGggk.', '.kggggggggk.', '.kgggGggggk.', '..kkggggkk..', '....knnk....', '....knnk....', '....knNk....', '..kkkkkkkk..', '............'],
  magasin: ['............', 'kk..........', '.kk.........', '..kkkkkkkkk.', '..kbbbbbbbk.', '..kbbbbbbk..', '...kbbbbbk..', '...kkkkkk...', '...k........', '...kkkkkkk..', '...kk..kk...', '...kk..kk...'],
  banque: ['.....kk.....', '...kkcckk...', '.kkcccccckk.', 'kkkkkkkkkkkk', '.kck.kk.kck.', '.kck.kk.kck.', '.kck.kk.kck.', '.kck.kk.kck.', '.kck.kk.kck.', 'kkkkkkkkkkkk', 'kcccccccccck', 'kkkkkkkkkkkk'],
  maison: ['.....kk.....', '....krrk....', '...krrrrk...', '..krrrrrrk..', '.krrrrrrrrk.', 'kkkkkkkkkkkk', '.kcccccccck.', '.kcbbcnnck..'.padEnd(12, '.'), '.kcbbcnncck.', '.kcccc nncck'.replace(' ', 'n').slice(0, 12), '.kkkkkkkkkk.', '............'],
  tourner: ['....kkkk..k.', '..kkbbbbkkk.', '.kbbkkkbbbk.', 'kbbk..kbbbk.', 'kbk..kkkkkk.', 'kbk.........', 'kbk......kk.', 'kbbk....kbk.', '.kbbkkkkbbk.', '..kbbbbbbk..', '...kkkkkk...', '............'],
  fermer: ['............', '.kk......kk.', 'krrk....krrk', '.krrk..krrk.', '..krrkkrrk..', '...krrrrk...', '...krrrrk...', '..krrkkrrk..', '.krrk..krrk.', 'krrk....krrk', '.kk......kk.', '............'],
  verrou: ['....kkkk....', '...kSSSSk...', '..kSk..kSk..', '..kSk..kSk..', '.kkkkkkkkkk.', '.kyyyyyyyok.', '.kyyykkyyok.', '.kyyykkyyok.', '.kyyyykyyok.', '.koooooooo k'.replace(' ', 'k').slice(0, 12), '.kkkkkkkkkk.', '............'],
  temps: ['...kkkkkk...', '..kwwwwwwk..', '.kwwwkwwwwk.', 'kwwwwkwwwwwk', 'kwwwwkwwwwwk', 'kwwwwkkkkwwk', 'kwwwwwwwwwwk', 'kwwwwwwwwwsk', '.kwwwwwwwsk.', '..ksssssk k.'.replace(' ', '.'), '...kkkkkk...', '............'],
  ok: ['............', '..........k.', '.........kgk', '........kggk', '.k.....kggk.', 'kgk...kggk..', 'kggk.kggk...', '.kggkggk....', '..kgggk.....', '...kgk......', '....k.......', '............'],
};
const ic = E.planche(Object.entries(I).map(([nom, g]) => ({ nom, im: E.grille(g.map(r => r.slice(0, 12)), P) })), 128); E.png(ic, path.join(A, 'icones.png'));

// --- Cadres de l'interface (9 parties) ---
const cadre = (fond, haut, bas, bord) => { const n = 12, px = []; for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) { const e = Math.min(x, y, n - 1 - x, n - 1 - y), coin = Math.min(x, n - 1 - x) + Math.min(y, n - 1 - y); px.push(coin < 2 ? null : e < 1 || coin < 3 ? E.rgb(bord) : y === 1 ? E.rgb(haut) : y >= n - 3 ? E.rgb(bas) : E.rgb(fond)); } return { W: n, H: n, px }; };
const cad = { panneau: cadre('#fff6e3', '#ffffff', '#ead7b4', '#3a2f4f'), bouton: cadre('#ffc247', '#ffe39a', '#db8f2c', '#3a2f4f'), bouton_on: cadre('#e9a638', '#db8f2c', '#db8f2c', '#3a2f4f'), calme: cadre('#efe2c6', '#fffaf0', '#cdb890', '#3a2f4f'), calme_on: cadre('#dccba6', '#cdb890', '#cdb890', '#3a2f4f'), gris: cadre('#cfc8d4', '#dfd9e3', '#aea5b6', '#77708a'), nuit: cadre('#453b66', '#5b5082', '#352c52', '#211a35'), vert: cadre('#7fd07a', '#b8f0a8', '#4a9a52', '#3a2f4f') };
const cp = E.planche(Object.entries(cad).map(([nom, im]) => ({ nom, im })), 128); E.png(cp, path.join(A, 'cadres.png'));

fs.writeFileSync(path.join(A, 'dessins.json'), JSON.stringify({ origine: [OX, OY], cases: [X / 8, Y / 8], porte: [PORTE[0] / 8, PORTE[1] / 8], meubles: infos, img_meubles: pl.rects, img_piece: pp.rects, img_lieux: lp.rects, img_icones: ic.rects, img_cadres: cp.rects, sols: Object.keys(SOLS), murs: Object.keys(MURS) }));
// Aperçu de contrôle
const ap = list.filter(l => l.nom.endsWith(':0') && (l.nom.includes(':0:') || l.nom.includes(':3:'))); E.png({ ...E.planche(ap, 620), }, '/tmp/apercu.png'.replace('/tmp', process.env.APERCU || '/tmp'), 2);
console.log(Object.keys(M).length, 'meubles,', list.length, 'images, planche', pl.W + 'x' + pl.H);
