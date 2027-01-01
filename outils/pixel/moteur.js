// Moteur de dessin : des formes simples vues en isométrique 2:1, un rayon par pixel.
// Repère : x vers la droite-bas, y vers la gauche-bas, z vers le haut. 1 unité = 1 pixel en x.
const fs = require('fs'), zlib = require('zlib');
const rgb = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16));
const mix = (c, t, f) => c.map((v, i) => Math.max(0, Math.min(255, Math.round(v * f + t[i] * (1 - f)))));
const sombre = (c, f) => mix(c, [46, 30, 92], f), clair = (c, f) => mix(c, [255, 246, 214], f);

// Une pièce de meuble :
//  ['b', x,y,z, l,p,h, couleur, texture]  boîte
//  ['s', cx,cy,cz, rx,ry,rz, couleur]     boule aplatie
//  ['c', cx,cy,z, r,r2,h, couleur, tex]   cylindre debout (r en bas, r2 en haut)
//  ['r', cx,cy,cz, rayon, axe, épaisseur, couleur] roue (axe 'x' ou 'y')
function tourne(p, w, d, r) {
  let [k, a, b, c, e, f, g, col, tex] = p, W = w, D = d;
  for (let i = 0; i < r; i++) {
    if (k === 'b') [a, b, e, f] = [D - b - f, a, f, e];
    else if (k === 's') [a, b, e, f] = [D - b, a, f, e];
    else if (k === 'r') [a, b, f] = [D - b, a, f === 'x' ? 'y' : 'x'];
    else [a, b] = [D - b, a];
    [W, D] = [D, W];
  }
  return [k, a, b, c, e, f, g, col, tex];
}
function formes(m, X, Y, r, o) {
  const [w, d] = m.taille, avant = ['y', null, null, 'x'][r];
  return m.pieces.map(p0 => {
    const q = tourne(p0, w, d, r), [k, a, b, c, e, f, g, col, tex] = q;
    const T = tex && ((face, x, y, z) => face === 't' ? tex('t', ...[[x, y], [y, e - x], [e - x, f - y], [f - y, x]][k === 'b' ? r : 0], z)
      : face === avant ? tex('a', r === 3 ? f - y : x, 0, z) : tex('c', x, y, z));
    return { k, a: a + X, b: b + Y, c, e, f, g, col: rgb(col), T, o };
  });
}
function touche(s, px, py) { // renvoie [t, face, éclairage, x, y, z]
  const { k, a, b, c, e, f, g } = s;
  if (k === 'b') {
    const t1 = a + e - px, t2 = b + f - py, t3 = c + g, t = Math.min(t1, t2, t3), u = Math.max(a - px, b - py, c);
    if (u >= t) return null;
    return [t, t === t3 ? 't' : t === t2 ? 'y' : 'x', null, px + t - a, py + t - b, t - c];
  }
  if (k === 's') {
    const ox = (px - a) / e, oy = (py - b) / f, oz = -c / g, dx = 1 / e, dy = 1 / f, dz = 1 / g;
    const A = dx * dx + dy * dy + dz * dz, B = ox * dx + oy * dy + oz * dz, C = ox * ox + oy * oy + oz * oz - 1, D = B * B - A * C;
    if (D <= 0) return null;
    const t = (-B + Math.sqrt(D)) / A, nx = ox + t * dx, ny = oy + t * dy, nz = oz + t * dz;
    return [t, 's', nz * .9 + ny * .32 - nx * .28, 0, 0, 0];
  }
  if (k === 'c') {
    let best = null; const top = c + g, x = px + top - a, y = py + top - b;
    if (x * x + y * y < f * f) return [top, 't', null, x + f, y + f, g];
    for (let z = top; z > c; z -= .5) { const R = e + (f - e) * (z - c) / g, X = px + z - a, Y = py + z - b; if (X * X + Y * Y < R * R) { best = [z, 's', (Y - X) / R * .55, X + R, Y + R, z - c]; break; } }
    return best;
  }
  if (k === 'r') { // e rayon, f axe, g épaisseur
    const t = f === 'x' ? a + g / 2 - px : b + g / 2 - py, u = f === 'x' ? py + t - b : px + t - a, v = t - c, R = Math.hypot(u, v);
    if (R > e) return null;
    if (R < e - 1.7 && R > 1.3 && Math.abs(u) > .6 && Math.abs(v) > .6) return null;
    return [t, f === 'x' ? 'x' : 'y', R > e - 1.7 ? null : .9, 0, 0, 0];
  }
}
function rendu(W, H, ox, oy, fs_, fond) {
  const n = W * H, col = Array(n).fill(null), id = new Int16Array(n).fill(-1), dep = new Float32Array(n).fill(-1e9), face = Array(n);
  for (let sy = 0; sy < H; sy++) for (let sx = 0; sx < W; sx++) {
    const cx = sx + .5 - ox, cy = sy + .5 - oy, px = cy + cx / 2, py = cy - cx / 2, k = sy * W + sx;
    for (const s of fs_) {
      const h = touche(s, px, py); if (!h || h[0] <= dep[k]) continue;
      let c = s.T && s.T(h[1], h[3], h[4], h[5]); if (c === 'vide') continue;
      c = c ? rgb(c) : s.col;
      const l = h[2];
      col[k] = l !== null ? (l > .72 ? clair(c, .82) : l > .25 ? clair(c, .94) : l > -.15 ? c : sombre(c, .8)) : h[1] === 't' ? clair(c, .9) : h[1] === 'y' ? c : sombre(c, .8);
      dep[k] = h[0]; id[k] = s.o; face[k] = h[1];
    }
  }
  const out = col.slice();
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    const k = y * W + x;
    if (y && id[k] > 0 && (face[k] === 'x' || face[k] === 'y') && face[k - W] === 't' && id[k - W] === id[k] && Math.abs(dep[k] - dep[k - W]) < 2.5) out[k] = clair(col[k], .74);
    for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      const a = x + dx, b = y + dy; if (a < 0 || b < 0 || a >= W || b >= H) continue;
      const m = b * W + a;
      if (id[m] > 0 && id[m] !== id[k] && dep[m] > dep[k] + 1) { out[k] = sombre(col[m], .32); break; }
    }
  }
  return { W, H, px: out.map(c => c || fond || null) };
}
// Dessine un meuble seul : image rognée + décalage depuis le coin (x0, y0) de sa place au sol.
function meuble(m, r) {
  const W = 190, H = 190, ox = 95, oy = 110, im = rendu(W, H, ox, oy, formes(m, 0, 0, r, 1));
  let x0 = W, y0 = H, x1 = 0, y1 = 0;
  im.px.forEach((c, i) => { if (c) { const x = i % W, y = i / W | 0; x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y); } });
  const w = x1 - x0 + 1, h = y1 - y0 + 1, px = [];
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) px.push(im.px[(y + y0) * W + x + x0]);
  return { W: w, H: h, px, dx: x0 - ox, dy: y0 - oy };
}
function grille(rows, pal) { const W = Math.max(...rows.map(r => r.length)); return { W, H: rows.length, px: rows.flatMap(r => [...r.padEnd(W, '.')].map(c => c === '.' ? null : rgb(pal[c]))) }; }
// Range des images dans une planche ; renvoie { W, H, px, rects }
function planche(list, W = 1024) {
  const tri = [...list].sort((a, b) => b.im.H - a.im.H); let x = 1, y = 1, l = 0; const pos = {};
  for (const { nom, im } of tri) { if (x + im.W + 1 > W) { x = 1; y += l + 1; l = 0; } pos[nom] = [x, y]; x += im.W + 1; l = Math.max(l, im.H); }
  const H = y + l + 1, px = Array(W * H).fill(null), rects = {};
  for (const { nom, im } of list) { const [X, Y] = pos[nom]; for (let j = 0; j < im.H; j++) for (let i = 0; i < im.W; i++) px[(Y + j) * W + X + i] = im.px[j * im.W + i]; rects[nom] = [X, Y, im.W, im.H, im.dx || 0, im.dy || 0]; }
  return { W, H, px, rects };
}
function png(im, file, s = 1) {
  const W = im.W * s, H = im.H * s, raw = Buffer.alloc((W * 4 + 1) * H);
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const c = im.px[(y / s | 0) * im.W + (x / s | 0)]; if (c) { const k = y * (W * 4 + 1) + 1 + x * 4; raw[k] = c[0]; raw[k + 1] = c[1]; raw[k + 2] = c[2]; raw[k + 3] = 255; } }
  const tab = []; for (let i = 0; i < 256; i++) { let c = i; for (let j = 0; j < 8; j++) c = c & 1 ? c >>> 1 ^ 0xedb88320 : c >>> 1; tab[i] = c >>> 0; }
  const crc = b => { let c = ~0 >>> 0; for (const v of b) c = tab[(c ^ v) & 255] ^ c >>> 8; return ~c >>> 0; };
  const ch = (t, d) => { const b = Buffer.concat([Buffer.from(t), d]), l = Buffer.alloc(4), e = Buffer.alloc(4); l.writeUInt32BE(d.length); e.writeUInt32BE(crc(b)); return Buffer.concat([l, b, e]); };
  const h = Buffer.alloc(13); h.writeUInt32BE(W, 0); h.writeUInt32BE(H, 4); h[8] = 8; h[9] = 6;
  fs.writeFileSync(file, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), ch('IHDR', h), ch('IDAT', zlib.deflateSync(raw, { level: 9 })), ch('IEND', Buffer.alloc(0))]));
}
module.exports = { rgb, mix, sombre, clair, formes, rendu, meuble, grille, planche, png };
