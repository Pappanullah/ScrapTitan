// node export.js <outdir> [-v] : builds the model, runs the self test, writes GLB, game-name GLB and manifest
require('./model.js');
const fs = require('fs'), path = require('path'), M = globalThis.MKModel;
const out = process.argv[2], m = M.build(M.SPEC), t = M.selfTest(m);
for (const r of t.rows) console.log(r.ok ? 'PASS' : 'FAIL', r.name, '|', r.info);
console.log('parts', m.parts.length, 'tris', t.tri, 'fit', m.fitScale.map(v => v.toFixed(3)).join(' '));
if (process.argv[3] === '-v') console.log(m.parts.map(p => p.name + ':' + p.triCount).join(' '));
if (out && t.ok) {
  fs.mkdirSync(out, { recursive: true });
  fs.writeFileSync(path.join(out, M.SPEC.id + '.glb'), t.bytes);
  fs.writeFileSync(path.join(out, M.SPEC.id + '_spielnamen.glb'), M.glb(m, true));
  fs.writeFileSync(path.join(out, M.SPEC.id + '_manifest.json'), JSON.stringify(M.manifest(m, t), null, 1));
}
