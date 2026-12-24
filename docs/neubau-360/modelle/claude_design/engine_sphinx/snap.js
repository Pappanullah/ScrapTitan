// browser helper: renders named states/cameras into one overlay picture
window.grid = async (list, cols) => { document.getElementById('sheet')?.remove(); const cv = document.querySelector('canvas'); const W = 1008, n = cols || 3, cw = W / n;
  const c = document.createElement('canvas'); c.id = 'sheet'; const rows = Math.ceil(list.length / n); c.width = W; c.height = rows * cw * .9; const x = c.getContext('2d');
  mkApp.ui.turntable = false; mkApp.ui.paused = false;
  list.forEach(([state, secs, cam, label], i) => { mkApp.reset(); mkApp.ui.turntable = false; mkApp.preset(cam || 'Three quarter'); if (/phase3/.test(label || '')) { mkApp.setState('phase3'); for (let k = 0; k < 190; k++) mkApp.tick(1 / 60); }
    mkApp.setState(state); for (let k = 0; k < Math.round(secs * 60); k++) mkApp.tick(1 / 60); mkApp.ui.paused = true; mkApp.tick(0.001); mkApp.ui.paused = false;
    const s = document.createElement('canvas'); s.width = cv.width; s.height = cv.height; s.getContext('2d').drawImage(cv, 0, 0);
    const o = document.querySelectorAll('canvas')[1]; const side = Math.min(s.width, s.height / .9);
    const gx = (i % n) * cw, gy = Math.floor(i / n) * cw * .9; x.fillStyle = '#bfe4ff'; x.fillRect(gx, gy, cw, cw * .9);
    x.drawImage(s, (s.width - side) / 2, 0, side, side * .9, gx, gy, cw, cw * .9); x.drawImage(o, (o.width - side) / 2, 0, side, side * .9, gx, gy, cw, cw * .9);
    x.fillStyle = '#2a1a20'; x.font = '700 18px system-ui'; x.fillText(label || state, gx + 8, gy + 22); });
  c.style.cssText = 'position:fixed;left:0;top:0;width:1008px;z-index:99'; document.body.appendChild(c); return 'ok'; };
