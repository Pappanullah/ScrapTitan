// lowest posed vertex per state (studs below the floor)
require('./model.js'); const M = globalThis.MKModel, m = M.build(M.SPEC);
const rot = (p, r) => { let [x, y, z] = p, c, s, t; c = Math.cos(r[2]); s = Math.sin(r[2]); t = x * c - y * s; y = x * s + y * c; x = t; c = Math.cos(r[0]); s = Math.sin(r[0]); t = y * c - z * s; z = y * s + z * c; y = t; c = Math.cos(r[1]); s = Math.sin(r[1]); t = x * c + z * s; z = -x * s + z * c; x = t; return [x, y, z]; };
for (const [name, S] of Object.entries(M.STATES)) { if (/entrance|respawn/.test(name)) continue; let low = 0, who = '';
  for (let f = 0; f < 40; f++) { const P = M.pose(name, S.d * f / 40, M.SPEC.personality);
    for (const p of m.parts) { if (/armor|plate_rivets|gear_decal/.test(p.name)) continue;
      for (const tri of p.tris) for (let v of tri) { let q = p; v = v.map((x, k) => x - p.pivot[k]);
        while (q) { const a = P[q.name]; if (a) v = rot(v.map((x, k) => x * a.s[k]), a.r).map((x, k) => x + a.t[k]); const off = M.restT(m, q); v = v.map((x, k) => x + off[k]); q = q.parent ? m.map[q.parent] : null; }
        const root = P[M.ROOT]; if (root) v = v.map((x, k) => x * root.s[k] + root.t[k]);
        if (v[1] < low) { low = v[1]; who = p.name; } } } }
  console.log(name, low.toFixed(2), who); }
