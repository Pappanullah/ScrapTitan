  function rebuild() {
    for (const m of meshes) for (const k of ['p', 'n', 'c', 'i']) gl.deleteBuffer(m[k]); // dispose: no leaks on rebuild
    const pal = Object.assign({}, spec.palette, PALETTES[ui.palette]); const s2 = Object.assign({}, spec, { palette: pal });
    model = M.build(s2); meshes = model.parts.map(p => mesh(p.geo.pos, p.geo.nrm, p.geo.col, p.geo.idx));
    ctrl = Controller(model, spec.personality);
    mats = model.parts.map(() => new Float32Array(16)); world = model.parts.map(() => new Float32Array(16));
    model.idx = {}; model.parts.forEach((p, i) => model.idx[p.name] = i);
    // export and tests always use the original palette
    const base = ui.palette === 'Original' ? model : M.build(spec);
    test = M.selfTest(base); test.model = base; fz = fuzz(base, spec.personality, 1000);
    test.rows.push({ name: 'State fuzz, 1000 random switches', ok: !fz.bad && fz.maxR < .6 && fz.maxT < 1.2 && fz.end === 'idle', info: fz.frames + ' frames, largest step ' + fz.maxR.toFixed(2) + ' rad / ' + fz.maxT.toFixed(2) + ' studs, ends ' + fz.end });
    test.rows.push({ name: 'Particle caps', ok: parts.N <= 400 && parts.max <= 24, info: 'pools of ' + parts.max + ', ' + parts.N + ' max of 400' });
    test.ok = test.rows.every(r => r.ok);
    audio.measure().then(r => { if (!r || dead) return; test.rows.push({ name: 'Sound peak below -3 dB (rendered offline)', ok: r.peak < -3, info: 'loudest: ' + r.name + ' at ' + r.peak.toFixed(1) + ' dB' }); test.ok = test.rows.every(x => x.ok); });
  }
  const posOf = name => { const i = model.idx[name]; return i === undefined ? [0, 3, 0] : [world[i][12], world[i][13], world[i][14]]; };
  const mid = name => { const i = model.idx[name], p = model.parts[i], w = world[i]; const x = (p.bounds.min[0] + p.bounds.max[0]) / 2 - p.pivot[0], y = (p.bounds.min[1] + p.bounds.max[1]) / 2 - p.pivot[1], z = (p.bounds.min[2] + p.bounds.max[2]) / 2 - p.pivot[2];
    return [w[0] * x + w[4] * y + w[8] * z + w[12], w[1] * x + w[5] * y + w[9] * z + w[13], w[2] * x + w[6] * y + w[10] * z + w[14]]; };
  const landing = () => [model.muzzle[0] - 2.6, .15, model.muzzle[2] - 5.0];

  function setState(s, fromDemo) {
    if (!fromDemo) demo = null;
    audio.unlock(); ctrl.play(s); prevU = 0; proj.on = false;
    ring.on = 0;
    if (s === 'alert') { audio.play('alert'); nums.push({ x: 0, y: 7.6, z: 0, t: 1.1, text: '!', c: '#ff7a1a', big: 1 }); }
    if (s === 'victory') { audio.play('jingle'); parts.emit('confetti', 0, 7, 0, 7, 24); }
    if (s === 'attack') { audio.play('whine'); ring.on = 1; ring.t = 0; const t = landing(); ring.x = t[0]; ring.z = t[2]; }
    if (s === 'attack2') audio.play('swoosh');
    if (s === 'stun') audio.play('stun');
    if (s === 'hit') doHit(); if (s === 'respawn') parts.clear();
    if (s === 'taunt') audio.play('click');
  }
  function doHit() { flash = ui.reduce ? 0 : .08; cam.punch = ui.reduce ? 0 : 1; audio.play('clonk');
    const p = mid('body'); parts.emit('spark', p[0], p[1], p[2] - 1.2, 5, 14); parts.emit('star', p[0], p[1] + .6, p[2] - 1.4, 2, 3); parts.emit('shard', p[0], p[1], p[2] - 1, 4, 8);
    nums.push({ x: p[0] + (hitCount % 3 - 1) * .9, y: p[1] + 2.2, z: p[2] - 1, t: 1, text: String(12 + (hitCount * 7) % 9), c: '#fff' }); hitCount++; if (nums.length > 8) nums.shift(); }

  /* events that depend on animation time: shots, impacts, bursts */
  function events() {
    const s = ctrl.state, S = STATES[s], T = S.loop ? ctrl.t % S.d : Math.min(ctrl.t, S.d);
    if (lastState !== s) { lastState = s; prevU = -1; }
    const at = x => prevU < x && T >= x;
    if (s === 'walk' && (at(.4) || at(1.2))) { audio.play('step'); parts.emit('smoke', (Math.random() - .5) * 2, .5, 2.2, 1, 3); }
    if (s === 'attack' && at(1.0)) { audio.play('fire'); ring.on = 1; const m = mid('cannon_core'), t = landing(); Object.assign(proj, { on: true, t: 0, fx: m[0], fy: m[1], fz: m[2] - .4, tx: t[0], tz: t[2] }); cam.shake = .5; parts.emit('smoke', m[0], m[1], m[2] - .4, 2, 8); parts.emit('star', m[0], m[1], m[2] - .8, 2, 4); }
    if (s === 'attack2' && at(.75)) { audio.play('swoosh'); cam.shake = .5; parts.emit('smoke', 0, 1, 2.4, 3, 14); }
    if (s === 'attack2' && at(.98)) { audio.play('splash'); parts.emit('star', 0, 1.6, -4.6, 5, 8); parts.emit('dust', 0, .3, -4, 6, 12); cam.shake = .8; }
    if (s === 'death' && at(.7)) { audio.play('pop'); cam.shake = 1; const c = mid('body'); parts.emit('shard', c[0], c[1], c[2], 9, 24); parts.emit('smoke', c[0], c[1] - 1, c[2], 4, 20); parts.emit('star', c[0], c[1] + 1, c[2] - 1, 5, 8); parts.emit('coin', c[0], c[1] + .5, c[2], 7, 24); audio.play('coins'); }
    if (s === 'respawn' && at(.7)) { audio.play('jingle'); parts.emit('star', 0, 4, -1.5, 5, 12); }
    if (s === 'victory' && (at(1.1) || at(1.95))) { audio.play('step'); parts.emit('dust', 0, .3, 0, 7, 12); }
    prevU = T;
  }
  function stepShot(dt) {
    if (!proj.on) return; proj.t += dt; const u = Math.min(1, proj.t / .85);
    proj.x = proj.fx + (proj.tx - proj.fx) * u; proj.z = proj.fz + (proj.tz - proj.fz) * u; proj.y = proj.fy * (1 - u) + .35 * u + 3.6 * u * (1 - u);
    parts.emit('trail', proj.x, proj.y, proj.z, .3, 1);
    if (u >= 1) { proj.on = false; ring.on = 2; ring.t = 0; ring.x = proj.tx; ring.z = proj.tz; audio.play('splash'); cam.shake = .6;
      parts.emit('charge', proj.tx, .6, proj.tz, 7, 20); parts.emit('star', proj.tx, 1, proj.tz, 3, 6); parts.emit('dust', proj.tx, .3, proj.tz, 6, 14); parts.emit('shard', proj.tx, .5, proj.tz, 5, 10); }
  }
  function ambient(dt) {
    emitT -= dt; if (emitT > 0) return;
    emitT = .42;
    const i = model.idx.cloud_vent, w = world[i];
    parts.emit('smoke', w[12] + .1, w[13] - .1, w[14] - .35, .5, 1);
    if (ctrl.state === 'idle' && Math.random() < .2) audio.play('psst');
    if (ctrl.state === 'walk') parts.emit('smoke', (Math.random() - .5) * 2.5, .5, 2.4, .6, 1);
    if (ctrl.state === 'stun') { const h = mid('head'); parts.emit('star', h[0] + Math.sin(clock * 5), h[1] + 1.3, h[2] + Math.cos(clock * 5), .2, 1); }
    if (ctrl.state === 'attack' && ctrl.t < 1) { const c = mid('cannon_core'); parts.emit('charge', c[0], c[1], c[2] - .5, 1.6, 6); emitT = .09; }
  }
