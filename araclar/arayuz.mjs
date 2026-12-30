// Arayüz dökümlerini PNG'ye çizer: node arayuz.mjs <json klasörü> <gorsel klasörü> <font.css> [ölçek] [süzgeç]
import fs from 'fs'; import path from 'path'; import { createRequire } from 'module';
const { chromium } = createRequire('/opt/node22/lib/node_modules/')('playwright');
const [, , K, G, F, OLC = '1', SUZ = ''] = process.argv;
const css = fs.readFileSync(F, 'utf8');
const gor = {}; for (const f of fs.readdirSync(G)) if (f.endsWith('.png')) gor[f.slice(0, -4)] = 'data:image/png;base64,' + fs.readFileSync(path.join(G, f)).toString('base64');
const b = await chromium.launch();
const p = await b.newPage({ deviceScaleFactor: +OLC });
await p.setContent(`<style>${css}*{box-sizing:border-box;margin:0}body{background:linear-gradient(#6fa9d8,#b9d8c0 55%,#6b8f4e 56%,#4d6e3a);overflow:hidden}div{position:absolute}.y{pointer-events:none;overflow:visible}</style><div id=k></div>`);
await p.evaluate((g) => { window.G = g; window.B = {}; return Promise.all(Object.entries(g).map(([k, u]) => new Promise((r) => { const i = new Image(); i.onload = () => { B[k] = [i.width, i.height]; r(); }; i.src = u; }))); }, gor);
await p.evaluate(() => {
  const rgba = (h, t) => `rgba(${parseInt(h.slice(1, 3), 16)},${parseInt(h.slice(3, 5), 16)},${parseInt(h.slice(5, 7), 16)},${1 - t})`;
  const grad = (g, bg, bt) => {
    const mul = (a, b) => '#' + [1, 3, 5].map((i) => Math.round(parseInt(a.slice(i, i + 2), 16) * parseInt(b.slice(i, i + 2), 16) / 255).toString(16).padStart(2, '0')).join('');
    const ts = [...new Set([...g.k.map((q) => q[0]), ...g.t.map((q) => q[0])])].sort((a, b) => a - b);
    const ara = (l, t, f) => { for (let i = 1; i < l.length; i++) if (t <= l[i][0]) { const u = (t - l[i - 1][0]) / Math.max(1e-6, l[i][0] - l[i - 1][0]); return f(l[i - 1][1], l[i][1], u); } return l[l.length - 1][1]; };
    const kr = (a, b, u) => '#' + [1, 3, 5].map((i) => Math.round(parseInt(a.slice(i, i + 2), 16) * (1 - u) + parseInt(b.slice(i, i + 2), 16) * u).toString(16).padStart(2, '0')).join('');
    return `linear-gradient(${g.a + 90}deg,${ts.map((t) => `${rgba(mul(ara(g.k, t, kr), bg), 1 - (1 - ara(g.t, t, (a, b, u) => a + (b - a) * u)) * (1 - bt))} ${t * 100}%`).join(',')})`;
  };
  window.ciz = (d) => {
    const e = document.createElement('div'); const s = e.style;
    s.left = d.x + 'px'; s.top = d.y + 'px'; s.width = d.w + 'px'; s.height = d.h + 'px'; s.isolation = 'isolate'; s.zIndex = d.z ?? 0;
    if (d.r) s.transform = `rotate(${d.r}deg)`;
    if (d.clip) s.overflow = 'hidden';
    if (d.kose) s.borderRadius = d.kose + 'px';
    if (d.bt < 1) s.background = d.gec ? grad(d.gec, d.bg, d.bt) : rgba(d.bg, d.bt);
    if (d.ciz) s.boxShadow = `0 0 0 ${d.ciz.k}px ${rgba(d.ciz.r, d.ciz.t)}`;
    if (d.vp) { const v = document.createElement('div'); v.style.cssText = 'inset:12%;border:2px dashed rgba(255,255,255,.5);border-radius:6px'; e.append(v); }
    if (d.img) {
      const v = document.createElement('div'); const q = v.style; const m = d.img; q.inset = '0'; q.opacity = 1 - m.t; q.borderRadius = s.borderRadius; const bo = B[m.u] || [1, 1];
      q.backgroundImage = G[m.u] ? `url(${G[m.u]})` : 'repeating-linear-gradient(45deg,#f0f 0 6px,#000 6px 12px)'; q.backgroundRepeat = 'no-repeat';
      if (m.sw) { const kx = d.w / m.sw, ky = d.h / m.sh; q.backgroundSize = `${bo[0] * kx}px ${bo[1] * ky}px`; q.backgroundPosition = `${-m.ox * kx}px ${-m.oy * ky}px`; } else { q.backgroundSize = m.fit == 'Fit' ? 'contain' : m.fit == 'Crop' ? 'cover' : '100% 100%'; q.backgroundPosition = 'center'; }
      e.append(v);
    }
    (Array.isArray(d.c) ? d.c : []).sort((a, b) => a.z - b.z || a.i - b.i).forEach((c, i) => { const q = ciz(c); q.style.zIndex = i + 1; e.append(q); });
    if (d.yazi) {
      const t = d.yazi; const v = document.createElement('div'); const q = v.style; v.className = 'y';
      q.cssText = `left:${t.d[0]}px;top:${t.d[1]}px;right:${t.d[2]}px;bottom:${t.d[3]}px;display:flex;flex-direction:column;justify-content:${{ Top: 'flex-start', Center: 'center', Bottom: 'flex-end' }[t.y]};z-index:0;opacity:${1 - t.s}`;
      const n = document.createElement('span'); n.style.cssText = `width:100%;display:block;font:${t.b}px ${t.f},"Noto Color Emoji",sans-serif;line-height:${1.17 * (t.lh || 1)};letter-spacing:${t.f == 'F' ? 0 : -0.03}em;text-align:${{ Left: 'left', Center: 'center', Right: 'right' }[t.x]};white-space:${t.w ? 'pre-wrap' : 'pre'};color:${t.r}`;
      if (!t.w && t.x != 'Left') { n.style.width = 'auto'; n.style.alignSelf = t.x == 'Right' ? 'flex-end' : 'center'; }
      if (d.gec && d.bt >= 1) { n.style.background = grad(d.gec, t.r, 0); n.style.webkitBackgroundClip = 'text'; n.style.color = 'transparent'; }
      if (t.rich) n.innerHTML = t.t.replace(/<font color="([^"]+)">/g, '<span style="color:$1">').replace(/<\/font>/g, '</span>'); else n.textContent = t.t;
      if (d.yciz) { n.style.webkitTextStroke = `${d.yciz.k * 2}px ${rgba(d.yciz.r, d.yciz.t)}`; n.style.paintOrder = 'stroke fill'; }
      v.append(n); e.prepend(v);
    }
    return e;
  };
});
for (const f of fs.readdirSync(K).filter((f) => f.endsWith('.json') && (!SUZ || SUZ.split(',').some((s) => f.startsWith(s))))) {
  const d = JSON.parse(fs.readFileSync(path.join(K, f)));
  await p.setViewportSize({ width: d.w, height: d.h });
  await p.evaluate((g) => { const k = document.getElementById('k'); k.replaceChildren(...g.sort((a, b) => a.z - b.z).map((e, i) => { const q = ciz(e); q.style.zIndex = i; return q; })); return document.fonts.ready; }, d.g);
  await p.screenshot({ path: path.join(K, f.replace('.json', '.png')) });
}
await b.close();
