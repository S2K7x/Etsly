// Icône de l'application (1024 × 1024) : une petite maison isométrique. node outils/pixel/icone.js
const E = require('./moteur'), { M } = require('./meubles'), path = require('path');
const N = 128, l = [], B = (x0, x1, y0, y1, z0, z1, c, T) => ({ k: 'b', a: x0, b: y0, c: z0, e: x1 - x0, f: y1 - y0, g: z1 - z0, col: E.rgb(c), T, o: 0 });
const X = 52, Y = 52;
l.push(B(0, X, 0, Y, -5, 0, '#c27a45', (f, x, y) => f === 't' ? (y % 8 < 1 ? '#99582f' : null) : '#6e4a3c'));
l.push(B(-4, 0, -4, Y, -5, 46, '#4fb3a9', (f, x, y, z) => f !== 'x' ? '#4a3a5c' : z > 48 ? '#fff0d8' : y > 20 && y < 42 && z > 20 && z < 42 ? (Math.min(y - 20, 42 - y, z - 20, 42 - z) < 2 || Math.abs(y - 31) < 1 ? '#fff3dc' : '#ffe08a') : null));
l.push(B(0, X, -4, 0, -5, 46, '#4fb3a9', (f, x, y, z) => f !== 'y' ? '#4a3a5c' : z > 48 ? '#fff0d8' : null));
let o = 1; const pose = (m, x, y, r, t) => l.push(...E.formes({ taille: [m.cases[0] * 8, m.cases[1] * 8], pieces: m.f(m.teintes[t]) }, x, y, r, o++));
pose(M.lit, 1, 1, 0, 0); pose(M.lampadaire, 28, 2, 0, 0); pose(M.grande_plante, 35, 34, 0, 0); pose(M.chat, 12, 35, 0, 0);
E.png(E.rendu(N, N, 64, 62, l, [255, 194, 71]), path.join(__dirname, '../../assets/icone.png'), 8);
