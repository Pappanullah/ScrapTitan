window.mkShot = (names, size, state, at) => { const a = window.mkApp; a.ui.turntable = false;
  let o = document.getElementById('sheet'); if (o) o.remove();
  const box = document.createElement('div'); box.id = 'sheet'; box.style.cssText = 'position:fixed;inset:0;background:#f2f5f8;z-index:99999;display:flex;flex-wrap:wrap;align-content:flex-start';
  const cv = document.querySelectorAll('canvas')[0];
  for (const n of names) { a.ui.paused = false; if (state) { a.reset(); a.ui.turntable = false; a.tick(0.05); a.setState(n.state || state); for (let i = 0; i < Math.round((n.at || at || 1) * 60); i++) a.tick(1 / 60); a.ui.paused = true; }
    a.preset(n.view || n); a.cam.shake = 0; a.cam.punch = 0; a.tick(0);
    const c = document.createElement('canvas'); c.width = size; c.height = size; const x = c.getContext('2d'); const s = Math.min(cv.width, cv.height);
    x.drawImage(cv, (cv.width - s) / 2, (cv.height - s) / 2, s, s, 0, 0, size, size); x.fillStyle = '#222'; x.font = '700 14px system-ui'; x.fillText((n.state || state || '') + ' ' + (n.view || n), 8, 18); box.appendChild(c); }
  document.body.appendChild(box); return 'ok'; };
