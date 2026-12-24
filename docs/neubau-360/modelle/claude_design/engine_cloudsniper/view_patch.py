# view.js = the shared viewer of engine_titan, with the character specific sections replaced
import io, os, re
D = os.path.dirname(os.path.abspath(__file__))
s = io.open(os.path.join(D, '../engine_titan/view.js'), encoding='utf-8').read()
def rep(a, b, n=1):
    global s
    assert a in s, a
    s = s.replace(a, b, n)
def block(a, b, new):
    global s
    i, j = s.index(a), s.index(b)
    s = s[:i] + new + s[j:]
rep('MegaKoloss engine, part 2', 'CloudSniper engine, part 2')
block('const PALETTES = {', '/* ---------- matrices', """const PALETTES = { Original: {}, Sunset: { blue: 'D9776A', deepblue: 'A8506A', brass: 'E3B23C', tan: 'B8782E', cloud: 'F6E3D6' },
  Storm: { blue: '6C6FB0', deepblue: '474A86', brass: 'B9C2CC', tan: '8C97A6', cloud: 'AEB7C6' }, Mint: { blue: '4FA58A', deepblue: '2F7A66', brass: 'D9A24A', tan: 'A8742F', cloud: 'E4F4EC' } };

""")
rep("""hum = ac.createOscillator(); hum.type = 'triangle'; hum.frequency.value = spec.sound.hum; humGain = ac.createGain(); humGain.gain.value = .07;""", """hum = ac.createOscillator(); hum.type = 'sine'; hum.frequency.value = spec.sound.hum; humGain = ac.createGain(); humGain.gain.value = .05;""")
block('  const c = spec.sound.clonk, w = spec.sound.whine;', '  api.names = Object.keys(SOUNDS);', """  const c = spec.sound.clonk, w = spec.sound.whine;
  const SOUNDS = {
    step: p => noise(.26, .22, 900 * p), psst: () => noise(.24, .1, 4200),
    whine: p => tone(w * p, 'triangle', 1.0, .22, w * 3), fire: p => { tone(170 * p, 'sine', .3, .6, 55); noise(.22, .35, 1500); },
    splash: p => { noise(.4, .35, 2600); tone(520 * p, 'sine', .25, .2, 180); }, swoosh: () => noise(.45, .26, 1700),
    clonk: p => { tone(c * p, 'square', .14, .2, c * .5); tone(900 * p, 'sine', .14, .14, 1600, .07); },
    pop: p => { tone(320 * p, 'square', .18, .26, 60); noise(.3, .35, 2500); }, coins: p => { for (let i = 0; i < 6; i++) tone((1400 + i * 190) * p, 'sine', .18, .09, null, .1 + i * .07); },
    jingle: p => [523, 659, 784, 1047].forEach((f, i) => tone(f * p, 'triangle', .24, .2, null, i * .12)),
    alert: p => { tone(440 * p, 'square', .09, .15); tone(760 * p, 'square', .14, .15, null, .1); },
    stun: p => [600, 500, 600, 500].forEach((f, i) => tone(f * p, 'sine', .16, .16, f * .8, i * .16)), click: p => tone(1000 * p, 'sine', .05, .15)
  };
  /* renders every sound through the same gain and compressor offline and reports the loudest peak */
  api.measure = async () => { const O = G.OfflineAudioContext || G.webkitOfflineAudioContext; if (!O) return null; let worst = { name: '', peak: -99 };
    for (const name of Object.keys(SOUNDS)) { const off = new O(1, 44100 * 1.4, 44100), k = off.createDynamicsCompressor(); k.threshold.value = -12; k.ratio.value = 12; k.attack.value = .003;
      const m = off.createGain(); m.gain.value = .5; m.connect(k); k.connect(off.destination);
      const keep = [ac, master, noiseBuf, api.vol, api.pan]; ac = off; master = m; noiseBuf = null; api.vol = 1.2; api.pan = 0; SOUNDS[name](1.05); [ac, master, noiseBuf, api.vol, api.pan] = keep;
      const data = (await off.startRendering()).getChannelData(0); let pk = 0; for (let i = 0; i < data.length; i++) pk = Math.max(pk, Math.abs(data[i]));
      const db = 20 * Math.log10(pk || 1e-5); if (db > worst.peak) worst = { name, peak: db }; }
    return worst; };
""")
rep("const tune = [220, 261.6, 329.6, 261.6, 220, 277.2, 329.6, 440];", "const tune = [220, 261.6, 329.6, 261.6, 220, 277.2, 329.6, 440]; // quiet bed under everything")
rep("timer = setInterval(() => { if (ac.state === 'running')", "timer = setInterval(() => { if (ac && ac.state === 'running')")
block('const KINDS = {', 'const CONF = ', """const KINDS = { smoke: { c: [.96, .97, 1], sh: 0, g: -.5, life: 1.4, size: .5 }, spark: { c: [1, .9, .35], sh: 1, g: 7, life: .5, size: .3 },
  star: { c: [1, 1, .8], sh: 1, g: 0, life: .5, size: .7 }, shard: { c: [.4, .65, .82], sh: 2, g: 14, life: 1.5, size: .36, bounce: .45 },
  coin: { c: [1, .8, .15], sh: 0, g: 14, life: 1.9, size: .34, bounce: .6 }, confetti: { c: null, sh: 2, g: 3, life: 2.4, size: .24 },
  charge: { c: [.5, .92, 1], sh: 0, g: 0, life: .4, size: .24 }, trail: { c: [.6, .95, 1], sh: 0, g: 0, life: .35, size: .42 }, dust: { c: [.9, .93, .97], sh: 0, g: -.2, life: .6, size: .55 } };
""")
rep("return { data: d, N, count: 0, reduce: false,", "return { data: d, N, max: 24, count: 0, reduce: false,")
rep("d[i * 8] = x + (Math.random() - .5); d[i * 8 + 1] = y + (Math.random() - .5); d[i * 8 + 2] = z + (Math.random() - .5);", "d[i * 8] = x + (Math.random() - .5) * .3; d[i * 8 + 1] = y + (Math.random() - .5) * .3; d[i * 8 + 2] = z + (Math.random() - .5) * .3;")
rep("vel[i * 3 + 1] = kind === 'smoke' || kind === 'dust' ? Math.random() * 1.5 :", "vel[i * 3 + 1] = kind === 'smoke' || kind === 'dust' ? Math.random() * .4 :")
rep("if (K.bounce && d[i * 8 + 1] < .4) { d[i * 8 + 1] = .4;", "if (K.bounce && d[i * 8 + 1] < .12) { d[i * 8 + 1] = .12;")
rep("""float g=mod(floor(vw.x/6.)+floor(vw.z/6.),2.);col=mix(vec3(.66,.86,.55),vec3(.74,.91,.62),g);
 float r=length(vw.xz);col*=1.-.38*smoothstep(13.,4.,r);col=mix(col,vec3(.80,.92,.86),smoothstep(60.,95.,r));}""", """float g=mod(floor(vw.x/1.6)+floor(vw.z/1.6),2.);col=mix(vec3(.74,.86,.95),vec3(.83,.92,.98),g);
 float r=length(vw.xz);col*=1.-.3*smoothstep(3.6,.8,r);col=mix(col,vec3(.82,.93,1.),smoothstep(18.,34.,r));}""")
rep("const cam = { yaw: .45, pitch: .12, dist: 74, target: [0, 14.5, 0], shake: 0, punch: 0 };", "const cam = { yaw: .5, pitch: .14, dist: 21, target: [0, 3.5, 0], shake: 0, punch: 0 };")
rep("const PRESETS = { Front: [0, .06, 72], Side: [Math.PI / 2, .06, 72], Back: [Math.PI, .06, 72], 'Three quarter': [.62, .14, 74], Top: [0, 1.45, 80], 'Game camera': [Math.PI - .3, .52, 92] };",
    "const PRESETS = { Front: [0, .06, 19], Side: [Math.PI / 2, .06, 21], Back: [Math.PI, .06, 19], 'Three quarter': [.62, .2, 21], Top: [0, 1.45, 23], 'Game camera': [Math.PI - .4, .5, 30] };")
rep("const nums = [], ring = { t: 0, on: 0, r: 0 },", "const proj = { on: false }, nums = [], ring = { t: 0, on: 0, x: 0, z: 0 },")
game = io.open(os.path.join(D, 'view_game.js'), encoding='utf-8').read()
block('  function rebuild() {', '  const VP = new Float32Array(16)', game + '\n')
rep("floor = flat([-100, -.05, -100, 100, -.05, -100, 100, -.05, 100, -100, -.05, 100]", "floor = flat([-40, -.03, -40, 40, -.03, -40, 40, -.03, 40, -40, -.03, 40]")
rep("t3[1] += (c[1] - 15) * ui.explode * .25; t3[2] += c[2] * ui.explode * .8;", "t3[1] += (c[1] - 3) * ui.explode * .35; t3[2] += c[2] * ui.explode * .4;")
rep("const tg = [c.target[0] + (Math.random() - .5) * sh,", "const tg = [c.target[0] + (Math.random() - .5) * sh * .3,")
rep("c.target[1] * ui.size + (Math.random() - .5) * sh,", "c.target[1] * ui.size + (Math.random() - .5) * sh * .3,")
rep("mPersp(PR, .5, asp, 1, 400);", "mPersp(PR, .5, asp, .5, 200);")
rep("ui.contrast ? .24 : .09", "ui.contrast ? .09 : .035")
rep("if (line && /rivets/.test(p.name)) return;", "if (line && p.glow) return;")
block('    if (ring.on && !view && md === 0) {', '    if (md === 0 && !view) drawParticles(h);', """    if (ring.on && !view && md === 0) { const tele = ring.on === 1, r = tele ? .7 + sm(ring.t / 1.0) * 1.1 : 1.6 + ring.t * 5;
      tmp.set(I); tmp[0] = r; tmp[10] = r; tmp[12] = ring.x; tmp[13] = .04; tmp[14] = ring.z;
      gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); gl.uniform1f(main.u.mode, 3); gl.uniform1f(main.u.alpha, tele ? .7 + .3 * Math.sin(ring.t * 18) : Math.max(0, 1 - ring.t * 1.8)); ringMesh.solid = 1; drawMesh(ringMesh, tmp); gl.disable(gl.BLEND); gl.uniform1f(main.u.alpha, 1); }
    if (proj.on && !view && md === 0) { tmp.set(I); tmp[12] = proj.x; tmp[13] = proj.y; tmp[14] = proj.z; gl.uniform1f(main.u.mode, 0); gl.uniform1f(main.u.glow, 1); ball.solid = 1; drawMesh(ball, tmp); gl.uniform1f(main.u.glow, 0); }
""")
rep("const ringMesh = (() => {", """const ball = (() => { const v = [], c = [], ix = []; for (let j = 0; j <= 6; j++) for (let i = 0; i <= 8; i++) { const a = i / 8 * Math.PI * 2, b = j / 6 * Math.PI - Math.PI / 2; v.push(Math.cos(a) * Math.cos(b) * .34, Math.sin(b) * .34, Math.sin(a) * Math.cos(b) * .34); c.push(.5, .91, 1); }
    for (let j = 0; j < 6; j++) for (let i = 0; i < 8; i++) { const k = j * 9 + i; ix.push(k, k + 9, k + 1, k + 1, k + 9, k + 10); } return mesh(new Float32Array(v), new Float32Array(v), new Float32Array(c), new Uint16Array(ix)); })();
  const ringMesh = (() => {""")
rep("const w = world[i], x = w[12], y = w[13], z = w[14] + (p.name === 'weak_core_4' ? .8 : -.9), c = srgb(p.hex);", "const q = mid(p.name), x = q[0], y = q[1], z = q[2] + (p.name === 'tank_lamp' ? .2 : -.2), c = srgb(p.hex);")
rep("(p.name === 'eye' ? 4.2 : 3.4) * ui.size * (1 + .08 * Math.sin(clock * 3)), 3]", "(/^eye/.test(p.name) ? 1.0 : p.name === 'cannon_core' ? 1.4 + (ctrl.state === 'attack' && ctrl.t < 1 ? ctrl.t * 1.4 : 0) : .7) * ui.size * (1 + .08 * Math.sin(clock * 3)), 3]")
rep("n.y += dt * 5;", "n.y += dt * 1.4;")
rep("const DEMO = ['entrance', 'idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'damage2', 'damage3', 'damage4', 'phase2', 'phase3', 'enrage', 'stun', 'stunned', 'taunt', 'victory', 'death', 'respawn'];", "const DEMO = ['respawn', 'idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'stun', 'taunt', 'victory', 'death'];")
rep("ctrl.step(step); events(); parts.reduce", "ctrl.step(step); events(); stepShot(step); parts.reduce")
rep("if (ring.on === 2 && ring.t > .6 || ring.on === 1 && ring.t > 1.4) ring.on = 0;", "if (ring.on === 2 && ring.t > .6 || ring.on === 1 && ring.t > 2.0) ring.on = 0;")
rep("audio.vol = clamp(74 / cam.dist, .5, 1.2); // farther camera, quieter titan", "audio.vol = clamp(21 / cam.dist, .5, 1.2); audio.pan = clamp(Math.sin(cam.yaw) * .25, -.3, .3); // farther camera, quieter")
s = re.sub(r"clamp\(cam\.dist \* (pinch / d|\(1 \+ e\.deltaY \* \.001\)), 40, 140\)", lambda m: "clamp(cam.dist * %s, 9, 45)" % m.group(1), s)
rep("const KEYS = ['idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'stun', 'death', 'victory'];", "const KEYS = ['idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'stun', 'death', 'victory'];")
rep("target: [0, 14.8, 0]", "target: [0, 3.4, 0]")
rep("const c = document.createElement('canvas'); c.width = c.height = size; const sw", "const c = document.createElement('canvas'); c.width = c.height = size; pose(); const sw")
rep("x.fillStyle = mode === 'silhouette' ? '#fff' : '#9fd8ff';", "x.fillStyle = mode === 'silhouette' ? '#fff' : '#aab4b8';")
rep("reset() { demo = null; parts.clear(); nums.length = 0; ring.on = 0; ctrl.level = 0; ctrl.phase = 1; ctrl.play('idle'); Object.assign(cam, { yaw: .45, pitch: .12, dist: 74 });", "reset() { demo = null; parts.clear(); nums.length = 0; ring.on = 0; proj.on = false; ctrl.play('idle'); Object.assign(cam, { yaw: .5, pitch: .14, dist: 21 });")
rep("downloadGLB: async () => { if (!test.ok) return 'Download is blocked while a Spec check line fails'; const m = test.model, enc = new TextEncoder(), id = m.spec.id;",
    "downloadGLB: async () => { if (!test.ok) return 'Download is blocked while a Spec check line fails'; const m = test.model, enc = new TextEncoder(), id = m.spec.id;\n      if (!(G.claude && G.claude.use)) return save(id + '.glb', new Blob([test.bytes], { type: 'model/gltf-binary' })); // opened as a plain file: the GLB itself")
rep("return { avgMs: sum / 180, worstMs: worst, peak };", "return { avgMs: sum / 180, worstMs: worst, peak };", 1)
rep("const CB = { none: [1,0,0, 0,1,0, 0,0,1],", "const CB = { none: [1,0,0, 0,1,0, 0,0,1], grey: [.2126,.2126,.2126, .7152,.7152,.7152, .0722,.0722,.0722],")
rep("fps.frames[fps.i++ % 120] = raw * 1000;", "if (raw > .25) return tick(.05); // a throttled background tab must not switch the effects down\n    fps.frames[fps.i++ % 120] = raw * 1000;")
# fuzz: no free spinning parts on this character
rep("if (!/propeller|shoulder_gear|hatch_gears/.test(c.names[(j / 9) | 0]) && d > maxR)", "if (d > maxR)")
# controller: the titan's damage and phase condition does not exist here
block('  c.play = s => {', '  c.step = dt => {', "  c.play = s => { if (!STATES[s]) return; from.set(cur); c.state = s; c.t = 0; c.fade = 0; c.fadeLen = s === 'hit' ? .12 : .3; };\n")
block('    // the state that causes a condition fades it in itself', '    reset(target);', "    const p = M.pose(c.state, c.t, c.per);\n")
io.open(os.path.join(D, 'view.js'), 'w', encoding='utf-8', newline='\n').write(s)

# peak level near -6 dB: the shared engine was about 14 dB too quiet for this sound set
s = io.open(os.path.join(D, 'view.js'), encoding='utf-8').read()
rep("master.gain.value = .5; master.connect", "master.gain.value = GAIN; master.connect")
rep("master.gain.value = m ? 0 : .5;", "master.gain.value = m ? 0 : GAIN;")
rep("const m = off.createGain(); m.gain.value = .5;", "const m = off.createGain(); m.gain.value = GAIN;")
rep("/* ---------- audio ---------- */", "/* ---------- audio ---------- */\nconst GAIN = 2.4;")
io.open(os.path.join(D, 'view.js'), 'w', encoding='utf-8', newline='\n').write(s)
