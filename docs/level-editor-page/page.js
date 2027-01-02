{
const $ = i => document.getElementById(i), R = Math.SQRT1_2;
const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
// the map lies as you see the game: the top of the picture is the level's +x +z
const P = (x, z) => [(-x + z) * R, -(x + z) * R];
const WHO = { A: 'axe man', T: 'trapper, quick and light', S: 'shield bearer', L: 'leader', B: 'bowman', G: 'big brute', K: 'knife man, leaps', M: 'smoke man, shields another' };
const txt = (x, y, s, o = '') => `<text x="${x.toFixed(1)}" y="${y.toFixed(1)}" text-anchor="middle" fill="var(--ink)" font-family="Mukta" ${o}>${esc(s)}</text>`;
const arrow = `<defs><marker id="ar" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5" markerHeight="5" orient="auto"><path d="M0 0L10 5L0 10z" fill="var(--him)"/></marker></defs>`;

function camp(d) { // at: [x, z], r: metres seen, e: enemies, go: his way, things
  const [cx, cy] = P(...d.at), k = 210 / d.r, q = (x, z) => { const [a, b] = P(x, z); return [(a - cx) * k + 210, (b - cy) * k + 190]; };
  let s = `<svg viewBox="0 0 420 380" role="img" aria-label="${esc(d.cap)}">${arrow}`;
  for (const r of d.road || []) s += `<polyline points="${r.map(p => q(...p).join()).join(' ')}" fill="none" stroke="var(--road)" stroke-width="${3.6 * k}" stroke-linecap="round" stroke-linejoin="round"/>`;
  if (d.ring) { const [x, y] = q(...d.at); s += `<circle cx="${x}" cy="${y}" r="${d.ring * k}" fill="var(--road)" stroke="var(--ink)" stroke-width="1.5"/>`; }
  for (const w of d.walls || []) s += `<polyline points="${w.map(p => q(...p).join()).join(' ')}" fill="none" stroke="var(--soft)" stroke-width="7"/>`;
  for (const [x, z] of d.trees || []) { const [a, b] = q(x, z); s += `<circle cx="${a}" cy="${b}" r="11" fill="#4f8f3a"/>`; }
  for (const b of d.beat || []) s += `<polyline points="${b.map(p => q(...p).join()).join(' ')}" fill="none" stroke="var(--foe)" stroke-width="1.5" stroke-dasharray="4 4"/>`;
  for (const g of d.go || []) s += `<polyline points="${g.map(p => q(...p).join()).join(' ')}" fill="none" stroke="var(--him)" stroke-width="3" marker-end="url(#ar)"/>`;
  for (const [t, x, z, l, dy] of d.things || []) {
    const [a, b] = q(x, z), y = dy || 24;
    s += { plate: `<circle cx="${a}" cy="${b}" r="11" fill="var(--gold)"/><circle cx="${a}" cy="${b}" r="5" fill="var(--bg)"/>`,
      wheel: `<circle cx="${a}" cy="${b}" r="10" fill="none" stroke="var(--ink)" stroke-width="3"/><path d="M${a - 10} ${b}h20M${a} ${b - 10}v20" stroke="var(--ink)" stroke-width="2"/>`,
      bars: `<path d="M${a - 11} ${b - 11}v22M${a - 4} ${b - 11}v22M${a + 4} ${b - 11}v22M${a + 11} ${b - 11}v22" stroke="var(--foe)" stroke-width="3"/>`,
      gong: `<circle cx="${a}" cy="${b}" r="11" fill="var(--gold)" stroke="var(--ink)" stroke-width="2"/>`,
      box: `<rect x="${a - 12}" y="${b - 9}" width="24" height="18" fill="var(--soft)"/>`,
      him: `<circle cx="${a}" cy="${b}" r="8" fill="var(--him)"/>`,
      friend: `<rect x="${a - 7}" y="${b - 7}" width="14" height="14" fill="var(--him)"/>`,
      lamp: `<path d="M${a} ${b - 12}q9 11 0 16q-9 -5 0 -16" fill="var(--gold)" stroke="var(--ink)"/>` }[t];
    const w = l.length * 3.3 + 4; s += txt(Math.min(Math.max(a, w), 420 - w), b + y, l, 'font-size="13"');
  }
  for (const [c, x, z, w] of d.e || []) {
    const [a, b] = q(x, z);
    s += `<circle cx="${a}" cy="${b}" r="12" fill="${w ? 'var(--bg)' : 'var(--foe)'}" stroke="${w ? 'var(--wave)' : 'var(--foe)'}" stroke-width="2.5" ${w ? 'stroke-dasharray="5 3"' : ''}/>` +
      `<text x="${a}" y="${b + 5}" text-anchor="middle" font-size="14" font-weight="700" font-family="Mukta" fill="${w ? 'var(--ink)' : 'var(--bg)'}">${c}</text>`;
  }
  s += `<path d="M22 358h${10 * k}" stroke="var(--ink)" stroke-width="2"/>` + `<text x="22" y="350" font-size="13" font-family="Mukta" fill="var(--ink)">10 metres</text></svg>`;
  const seen = [...new Set((d.e || []).map(x => x[0]))].map(c => `${c} ${WHO[c]}`).join(', ');
  return s + `<figcaption>${esc(d.cap)}${seen ? ` Red: there from the start.${d.e.some(x => x[3]) ? ' Dashed: comes later.' : ''} ${seen}.` : ''}</figcaption>`;
}

function chase() {
  const a = [['Catch up', 'Fly nearer until the chariot is within reach'], ['Break the bow', '2 strikes, dodge the arrows'], ['Break the chariot', '2 strikes at the wheels from below'], ['Reach Sita', 'About 11 seconds, his wings fail']];
  const w = [100, 86, 64, 34];
  return `<svg viewBox="0 0 420 330" role="img" aria-label="Four acts of the chase, his strength falling">` + a.map(([t, u], i) =>
    `<rect x="16" y="${16 + i * 78}" width="${388 * w[i] / 100}" height="26" fill="var(--him)"/>` + `<text x="24" y="${35 + i * 78}" font-size="15" font-weight="700" font-family="Mukta" fill="var(--bg)">${i + 1}. ${t}</text>` +
    `<text x="16" y="${60 + i * 78}" font-size="14" font-family="Mukta" fill="var(--ink)">${u}</text>`).join('') + `</svg><figcaption>The bar is the strength of Jatayu's wings. It falls with every act and nobody says so: you feel it in the steering.</figcaption>`;
}

function rows() {
  const r = [['Highest sluice', 70, 'Row 3, at the far end'], ['Lowest sluice', 175, 'Row 2, a stone blocks it'], ['Middle sluice', 280, 'Row 1, nearest']];
  let s = `<svg viewBox="0 0 420 340" role="img" aria-label="Three channels run from one trough to three burning rows">${arrow}<ellipse cx="385" cy="175" rx="42" ry="76" fill="var(--him)"/>` + txt(385, 180, 'Pond', 'font-size="14" style="fill:var(--bg)"') + `<rect x="306" y="36" width="20" height="278" fill="var(--him)"/>` + txt(316, 28, 'Trough', 'font-size="14"');
  for (const [a, y, b] of r) {
    s += `<path d="M306 ${y}H34" stroke="var(--him)" stroke-width="5" marker-end="url(#ar)"/><rect x="298" y="${y - 12}" width="10" height="24" fill="var(--gold)"/>`;
    for (let i = 0; i < 6; i++) s += `<circle cx="${60 + i * 38}" cy="${y - 20}" r="11" fill="var(--foe)"/>`;
    s += `<text x="40" y="${y + 22}" font-size="14" font-family="Mukta" fill="var(--ink)">${b}</text><text x="290" y="${y + 22}" text-anchor="end" font-size="14" font-weight="700" font-family="Mukta" fill="var(--ink)">${a}</text>`;
  }
  return s + `<rect x="196" y="163" width="24" height="24" fill="var(--soft)"/></svg><figcaption>Water always leaves the trough by its lowest open sluice. While a lower one is open, a higher one stays dry. Red: burning trees. The grey block is the stone you break.</figcaption>`;
}

function gallery() {
  const X = u => 16 + u * 10.4, up = 120, lo = 236;
  let s = `<svg viewBox="0 0 420 320" role="img" aria-label="Side view of two galleries with plates and gates">` + `<path d="M${X(5)} ${up}H404M${X(3)} ${lo}H404" stroke="var(--ink)" stroke-width="5"/><path d="M${X(0)} ${lo + 50}L${X(4)} ${lo}L${X(8)} ${up}" fill="none" stroke="var(--soft)" stroke-width="5"/>`;
  const gate = (u, y, l) => `<path d="M${X(u) - 5} ${y - 62}v60M${X(u) + 5} ${y - 62}v60" stroke="var(--foe)" stroke-width="4"/>` + txt(X(u), y - 68, l, 'font-size="14" font-weight="700"');
  const plate = (u, y, l) => `<rect x="${X(u) - 14}" y="${y - 9}" width="28" height="8" fill="var(--gold)"/>` + txt(X(u), y + 20, l, 'font-size="13"');
  s += gate(21, up, 'A') + gate(21, lo, 'B') + gate(29.5, up, 'C') + plate(10, lo, 'Plate 1 opens A') + plate(25, up, 'Plate 2 opens B') + plate(27, lo, 'Plate 3 opens C');
  s += `<circle cx="${X(34.5)}" cy="${up - 18}" r="13" fill="none" stroke="var(--ink)" stroke-width="3"/>` + txt(X(34.5), up + 20, 'Wheel', 'font-size="13"');
  s += `<rect x="${X(14)}" y="${up - 20}" width="18" height="18" fill="var(--soft)"/><rect x="${X(14)}" y="${lo - 20}" width="18" height="18" fill="var(--soft)"/>` + txt(X(14.8), lo - 28, 'Fallen drums', 'font-size="13"') + txt(X(3), 306, 'Broad steps', 'font-size="13"');
  return s + `</svg><figcaption>Seen from the side, as in the game. Each plate holds open one gate on the other floor, so the two of you take turns.</figcaption>`;
}

function boss(d) {
  let s = `<svg viewBox="0 0 420 ${40 + d.stages.length * 92}" role="img" aria-label="${esc(d.cap)}"><text x="14" y="24" font-size="15" font-weight="700" font-family="Mukta" fill="var(--ink)">His health, ${d.hp} points</text>`;
  d.stages.forEach(([a, b, t, u], i) => {
    const y = 38 + i * 92;
    s += `<rect x="14" y="${y}" width="392" height="18" fill="var(--bg)"/><rect x="${14 + 392 * b}" y="${y}" width="${392 * (a - b)}" height="18" fill="var(--foe)"/>` +
      `<text x="14" y="${y + 38}" font-size="15" font-weight="700" font-family="Mukta" fill="var(--ink)">${esc(t)}</text><text x="14" y="${y + 58}" font-size="14" font-family="Mukta" fill="var(--ink)">${esc(u)}</text>`;
  });
  return s + `</svg><figcaption>${esc(d.cap)}</figcaption>`;
}
const DRAW = { chase, rows, gallery };
const draw = d => d.boss ? boss(d.boss) + (d.at ? camp(d) : '') : d.own ? DRAW[d.own]() : d.at ? camp(d) : '';

function over(L) {
  const pts = L.steps.filter(s => s.pin), q = ([x, z]) => P(x, z), all = [...L.road.flat(), ...pts.map(s => s.pin)].map(q);
  const x0 = Math.min(...all.map(p => p[0])) - 10, x1 = Math.max(...all.map(p => p[0])) + 10, y0 = Math.min(...all.map(p => p[1])) - 10, y1 = Math.max(...all.map(p => p[1])) + 10;
  let s = `<svg viewBox="${x0} ${y0} ${x1 - x0} ${y1 - y0}" role="img" aria-label="Map of ${esc(L.name)} with the numbered steps">`;
  for (const r of L.road) s += `<polyline points="${r.map(p => q(p).join()).join(' ')}" fill="none" stroke="#2c6b5c" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>`;
  for (const t of pts) { const [a, b] = q(t.pin); s += `<a href="#${t.id}" class="pin" aria-label="Step ${t.n}, ${esc(t.t)}"><circle cx="${a}" cy="${b}" r="4.6" fill="${t.foe ? '#ff6b57' : '#f2a516'}"/><text x="${a}" y="${b + 1.9}" text-anchor="middle" font-size="5.4" font-weight="700" font-family="Mukta" fill="#1d1400">${t.n}</text></a>`; }
  return s + '</svg>';
}

let db = null, notes = {}, now = null;
const key = 'vanara-level-notes';
try { notes = JSON.parse(localStorage.getItem(key)) || {}; } catch {}
const keep = () => { try { localStorage.setItem(key, JSON.stringify(notes)); } catch {} };

function show(L) {
  now = L;
  $('tabs').innerHTML = LEVELS.map(x => `<a href="#${x.id}" aria-current="${x === L}">${esc(x.name)}</a>`).join('');
  $('over').innerHTML = over(L);
  $('sum').innerHTML = L.sum.map(([a, b]) => `<div><b>${esc(a)}</b>${esc(b)}</div>`).join('');
  $('steps').innerHTML = L.steps.map(s => `<section id="${s.id}"><h2><span class="n">${s.n}</span>${esc(s.t)}</h2><p class="where">${esc(s.w)}</p><figure>${draw(s.d || {})}</figure><div>` +
    `<ol class="l">${s.l.map(x => `<li>${esc(x)}</li>`).join('')}</ol>` +
    (s.say ? `<details${s.say.length < 5 ? ' open' : ''}><summary>What they say</summary><div class="say">${s.say.map(([a, b]) => `<div><b>${esc(a)}:</b> ${esc(b)}</div>`).join('')}</div></details>` : '') +
    (s.c ? `<p class="new"><strong>New in this build:</strong> ${esc(s.c)}</p>` : '') +
    `<label for="n-${s.id}">Your note on step ${s.n}</label><textarea id="n-${s.id}" data-s="${s.id}"></textarea><div class="st" id="s-${s.id}" role="status"></div></div></section>`).join('');
  for (const t of document.querySelectorAll('textarea')) t.value = notes[t.dataset.s] || '';
}
function route() {
  const h = location.hash.slice(1), L = LEVELS.find(x => x.id === h || x.steps.some(s => s.id === h)) || LEVELS[0];
  if (L !== now) show(L);
  if (L.id !== h && h) $(h)?.scrollIntoView();
}
const wait = {}, busy = {};
async function save(id) {
  const st = $('s-' + id);
  if (!db) { if (st) st.textContent = 'Kept in this browser only. Use "Copy all my notes" below to send it.'; return; }
  if (busy[id]) { busy[id] = 2; return; }
  busy[id] = 1;
  const v = notes[id];
  try { await db.doc('notes/' + id).set({ text: v, step: id, at: new Date().toISOString() }); if ($('s-' + id)) $('s-' + id).textContent = 'Saved. I can read it.'; }
  catch { if ($('s-' + id)) $('s-' + id).textContent = 'Not saved online, kept in this browser.'; }
  const more = busy[id] === 2; busy[id] = 0;
  if (more) save(id);
}
document.addEventListener('input', e => {
  const id = e.target.dataset?.s; if (!id) return;
  notes[id] = e.target.value; keep(); clearTimeout(wait[id]);
  $('s-' + id).textContent = 'Writing ...'; wait[id] = setTimeout(() => { wait[id] = 0; save(id); }, 900);
});
$('copy').addEventListener('click', async () => {
  const out = LEVELS.flatMap(L => L.steps.filter(s => (notes[s.id] || '').trim()).map(s => `${L.name}, step ${s.n} (${s.t}): ${notes[s.id].trim()}`)).join('\n');
  try { await navigator.clipboard.writeText(out || 'No notes yet.'); $('copied').textContent = out ? 'Copied.' : 'You have no notes yet.'; } catch { $('copied').textContent = 'Copying was refused by the browser.'; }
});
addEventListener('hashchange', route); show(LEVELS.find(x => x.id === location.hash.slice(1) || x.steps.some(s => s.id === location.hash.slice(1))) || LEVELS[0]); route(); if (location.hash) $(location.hash.slice(1))?.scrollIntoView();
(async () => {
  db = await window.claude?.use?.('db') || null; if (!db) return;
  db.collection('notes').onSnapshot(q => { for (const d of q.docs) { const v = d.data(); if (typeof v.text !== 'string' || wait[d.id] || busy[d.id]) continue; notes[d.id] = v.text; const t = $('n-' + d.id); if (t && t !== document.activeElement) t.value = v.text; } keep(); }, () => {});
})();
}
