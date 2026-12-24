// Colours for the models that tools/prepare_models.mjs makes. Settings (in tools/models.json):
//   dye   {material name or "*": "gold" | "gild" | "garuda" | "ebony"}: changes the colours in the picture on the model
//   stamp {at: [x, y], size}: a gold ten-pointed sun on black (the ten-headed king's), painted on the front, metres in the finished model
//   coat  {back, belly, leg: [r, g, b], spots}: fur for an animal without a picture, painted corner by corner
import sharp from 'sharp';
const hsv = (r, g, b) => { const x = Math.max(r, g, b), d = x - Math.min(r, g, b); const h = !d ? 0 : x === r ? ((g - b) / d + 6) % 6 : x === g ? (b - r) / d + 2 : (r - g) / d + 4; return [h * 60, x ? d / x : 0, x / 255]; };
const rgb = (h, s, v) => { const f = n => { const k = (n + h / 60) % 6; return 255 * (v - v * s * Math.max(0, Math.min(k, 4 - k, 1))); }; return [f(5), f(3), f(1)]; };
const lerp = (a, b, k) => a.map((x, i) => x + (b[i] - x) * k);
const DYES = {
	// anything to gold, light and dark kept
	gold: (h, s, v) => { const l = Math.pow(v, 0.7); return [255 * l, 185 * l, 62 * l * l]; },
	// only the dark brown parts to gold; stone and black windows stay
	gild: (h, s, v) => s > 0.3 && v < 0.5 ? DYES.gold(h, s, Math.min(1, v * 3.4)) : rgb(h, s, v),
	// greens to gold, blues and purples to deep red: the golden-red king of birds
	garuda: (h, s, v) => h > 65 && h < 190 ? rgb(38, Math.min(1, s * 1.05), Math.min(1, v * 1.25)) : h >= 190 && h < 345 ? rgb(4, Math.min(1, s * 1.1), v * 0.85) : rgb(h, s, v),
	// blue and grey to near black, the lightest parts to gold
	ebony: (h, s, v) => { const dark = [30 * v + 8, 24 * v + 6, 22 * v + 6], gold = [255 * v, 186 * v, 70 * v]; return lerp(dark, gold, Math.max(0, Math.min(1, (v - 0.45) / 0.2))); },
};
export async function dye(doc, spec) {
	const done = new Set();
	for (const m of doc.getRoot().listMaterials()) {
		const f = DYES[spec[m.getName()] ?? spec['*']], t = m.getBaseColorTexture();
		if (!f || !t || done.has(t)) continue;
		done.add(t);
		const { data, info } = await sharp(t.getImage()).ensureAlpha().raw().toBuffer({ resolveWithObject: true });
		for (let i = 0; i < data.length; i += 4) { const c = f(...hsv(data[i], data[i + 1], data[i + 2])); for (let j = 0; j < 3; j++) data[i + j] = Math.max(0, Math.min(255, c[j])); }
		t.setImage(await sharp(data, { raw: info }).png().toBuffer()).setMimeType('image/png');
	}
}

export function cutJoints(doc, starts) {
	for (const n of doc.getRoot().listNodes()) {
		const sk = n.getSkin(), me = n.getMesh();
		if (!sk || !me) continue;
		const bad = new Set(sk.listJoints().map((j, i) => starts.some(s => j.getName().startsWith(s)) ? i : -1));
		for (const p of me.listPrimitives()) {
			const J = p.getAttribute('JOINTS_0'), W = p.getAttribute('WEIGHTS_0'), ix = p.getIndices(), keep = [];
			const main = i => { const w = W.getElement(i, []); return J.getElement(i, [])[w.indexOf(Math.max(...w))]; };
			for (let i = 0; i < ix.getCount(); i += 3) { const t = [0, 1, 2].map(k => ix.getScalar(i + k)); if (!t.some(v => bad.has(main(v)))) keep.push(...t); }
			ix.setArray(Uint32Array.from(keep));
		}
	}
}

const hash = (x, y, z) => { const s = Math.sin(x * 127.1 + y * 311.7 + z * 74.7) * 43758.5453; return s - Math.floor(s); };
export function coat(doc, scene, c) {
	for (const me of doc.getRoot().listMeshes()) for (const p of me.listPrimitives()) {
		const P = p.getAttribute('POSITION'), N = p.getAttribute('NORMAL'), n = P.getCount(), out = new Float32Array(n * 4), up = 'xyz'.indexOf(c.up ?? 'y');
		let lo = 1e9, hi = -1e9;
		for (let i = 0; i < n; i++) { const y = P.getElement(i, [])[up]; lo = Math.min(lo, y); hi = Math.max(hi, y); }
		const s = 40 / (hi - lo);
		for (let i = 0; i < n; i++) {
			const v = P.getElement(i, []), y = (v[up] - lo) / (hi - lo), ny = N ? N.getElement(i, [])[up] : 0;
			let k = lerp(c.belly, c.back, Math.max(0, Math.min(1, (y - 0.45) * 2.2 + ny * 0.35)));
			k = lerp(c.leg, k, Math.max(0, Math.min(1, (y - 0.22) / 0.2)));
			const g = 0.78 + 0.44 * hash(...v.map(x => Math.round(x * s)));
			out.set([...k.map(x => Math.min(1, x * g)), 1], i * 4);
		}
		p.setAttribute('COLOR_0', doc.createAccessor().setType('VEC4').setBuffer(doc.getRoot().listBuffers()[0]).setArray(out));
		p.getMaterial()?.setBaseColorFactor([1, 1, 1, 1]).setMetallicFactor(0).setRoughnessFactor(0.92);
	}
}

// Every picture no bigger than needed: colours up to `most` pixels, the rest half that; JPEG unless
// see-through parts need more. Leaves and hair are cut out, not blended, so nothing shows through wrongly.
export async function pictures(doc, most) {
	const clear = new Set(), root = doc.getRoot();
	for (const m of root.listMaterials()) {
		if (m.getAlphaMode() === 'OPAQUE') continue;
		const t = m.getBaseColorTexture();
		const st = t ? await sharp(t.getImage()).stats() : null;
		if (t && !st.isOpaque) { clear.add(t); if (m.getAlphaMode() === 'BLEND') m.setAlphaMode('MASK').setAlphaCutoff(0.4); } else if (m.getBaseColorFactor()[3] > 0.95) m.setAlphaMode('OPAQUE');
	}
	const colour = new Set(root.listMaterials().map(m => m.getBaseColorTexture()));
	for (const t of root.listTextures()) {
		const side = colour.has(t) ? most : Math.min(512, most);
		const img = sharp(t.getImage()).resize(side, side, { fit: 'inside', withoutEnlargement: true });
		if (clear.has(t)) t.setImage(await img.png({ compressionLevel: 9 }).toBuffer()).setMimeType('image/png');
		else t.setImage(await img.removeAlpha().jpeg({ quality: 88, chromaSubsampling: '4:4:4' }).toBuffer()).setMimeType('image/jpeg');
		t.setURI('');
	}
}

export async function stamp(doc, { at, size }) {
	const look = (x, y) => { // x, y from -1 to 1
		const r = Math.hypot(x, y), a = Math.atan2(y, x) / (Math.PI * 2) * 10, ray = Math.abs(a - Math.round(a)) * 2;
		if (r > 1) return null;
		if (r > 0.9 || r < 0.34 || (r > 0.4 && r < 0.42 + 0.4 * (1 - ray))) return [196, 146, 52];
		return [24, 18, 18];
	};
	for (const n of doc.getRoot().listNodes()) {
		if (!n.getMesh()) continue;
		const w = n.getWorldMatrix(), W = v => [0, 1, 2].map(i => w[i] * v[0] + w[4 + i] * v[1] + w[8 + i] * v[2] + w[12 + i]);
		for (const p of n.getMesh().listPrimitives()) {
			const t = p.getMaterial()?.getBaseColorTexture();
			if (!t) continue;
			const { data, info } = await sharp(t.getImage()).removeAlpha().raw().toBuffer({ resolveWithObject: true });
			const P = p.getAttribute('POSITION'), U = p.getAttribute('TEXCOORD_0'), ix = p.getIndices();
			for (let i = 0; i < ix.getCount(); i += 3) {
				const c = [0, 1, 2].map(k => ix.getScalar(i + k)), q = c.map(k => W(P.getElement(k, [])));
				if (!q.some(v => Math.hypot(v[0] - at[0], v[1] - at[1]) < size * 1.2)) continue;
				const nz = (q[1][0] - q[0][0]) * (q[2][1] - q[0][1]) - (q[1][1] - q[0][1]) * (q[2][0] - q[0][0]);
				if (nz <= 0) continue;
				const u = c.map(k => U.getElement(k, []).map((x, j) => (x - Math.floor(x)) * (j ? info.height : info.width)));
				const d = (u[1][0] - u[0][0]) * (u[2][1] - u[0][1]) - (u[2][0] - u[0][0]) * (u[1][1] - u[0][1]);
				if (Math.abs(d) < 1e-6) continue;
				const lo = j => Math.floor(Math.min(...u.map(v => v[j]))) - 1, hi = j => Math.ceil(Math.max(...u.map(v => v[j]))) + 1;
				for (let y = Math.max(0, lo(1)); y <= Math.min(info.height - 1, hi(1)); y++) for (let x = Math.max(0, lo(0)); x <= Math.min(info.width - 1, hi(0)); x++) {
					const b = ((x + 0.5 - u[0][0]) * (u[2][1] - u[0][1]) - (u[2][0] - u[0][0]) * (y + 0.5 - u[0][1])) / d;
					const g = ((u[1][0] - u[0][0]) * (y + 0.5 - u[0][1]) - (x + 0.5 - u[0][0]) * (u[1][1] - u[0][1])) / d;
					if (b < -0.15 || g < -0.15 || b + g > 1.15) continue;
					const o = [0, 1].map(j => q[0][j] + b * (q[1][j] - q[0][j]) + g * (q[2][j] - q[0][j]));
					const k = look((o[0] - at[0]) / size, (o[1] - at[1]) / size);
					if (k) for (let j = 0; j < 3; j++) data[(y * info.width + x) * 3 + j] = k[j];
				}
			}
			t.setImage(await sharp(data, { raw: info }).jpeg({ quality: 90 }).toBuffer()).setMimeType('image/jpeg');
		}
	}
}
