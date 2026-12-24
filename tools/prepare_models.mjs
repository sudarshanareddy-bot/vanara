// Makes light, right-sized copies of downloaded models (GLB), for slice/creature.gd
// and slice/things.gd. Skeletons and animations stay whole.
//   npm i @gltf-transform/core @gltf-transform/extensions @gltf-transform/functions meshoptimizer sharp
//   node tools/prepare_models.mjs <downloads folder> <out folder> [name ...]
// Into <out>/things, or <out>/creatures when it has clips. Downloads lie in <downloads>/<first six letters of the Sketchfab id>/src.glb
// (tools/models.json says which, and CREDITS.md has the links).
//
// tools/models.json, for each name:
//   id     first six letters of the Sketchfab id
//   file   or a model that is in the project already
//   size   [axis, metres]: how big it is, along x, y or z, after turning
//   turn   degrees about the upright, so that its front looks along +z; tip: [x, z] degrees first
//   tris   about how many triangles to keep; tex: largest texture side (1024)
//   clips  {new name: name in the download}: only these animations are kept
//   soft   throw the normals away and make smooth ones: for scans that will not simplify
//   drop   parts to leave out, by the beginning of the mesh, node or material name
//   sink   metres to lower it; mid: true keeps its middle, not its foot, at the origin
//   make, spine   movements: see tools/move_models.mjs
//   dye, coat     colours: see tools/paint_models.mjs;  dropjoints: beginnings of bone names whose skin is left out
//   sideways  clips in which it goes sideways, as crabs do;  main: the clip it is measured in;  at: second of the first clip
//   paint  {material name or "*": {color: [r,g,b], metal, rough, keep: true keeps the texture}}
import { NodeIO, getBounds, Logger } from '@gltf-transform/core';
import { ALL_EXTENSIONS } from '@gltf-transform/extensions';
import { dedup, prune, weld, simplify, flatten, join, resample, unpartition, dequantize, metalRough } from '@gltf-transform/functions';
import { MeshoptSimplifier, MeshoptDecoder } from 'meshoptimizer';
import fs from 'fs';
import { moves, pose, pace, spine, quat, length } from './move_models.mjs';
import { dye, coat, cutJoints, pictures, stamp } from './paint_models.mjs';

const [src, out, ...only] = process.argv.slice(2);
const SPECS = JSON.parse(fs.readFileSync(new URL('./models.json', import.meta.url)));
await MeshoptSimplifier.ready;
await MeshoptDecoder.ready;
const io = new NodeIO().setLogger(new Logger(Logger.Verbosity.WARN)).registerExtensions(ALL_EXTENSIONS).registerDependencies({ 'meshopt.decoder': MeshoptDecoder });

const prims = doc => doc.getRoot().listMeshes().flatMap(m => m.listPrimitives());
function smooth(doc, p) { // soft normals, the same for all corners that share a place
	const pos = p.getAttribute('POSITION'), ix = p.getIndices(), sum = new Map(), key = v => v.map(c => c.toFixed(5)).join();
	const P = i => pos.getElement(i, []);
	for (let i = 0; i < ix.getCount(); i += 3) {
		const [a, b, c] = [0, 1, 2].map(j => P(ix.getScalar(i + j)));
		const u = b.map((v, j) => v - a[j]), w = c.map((v, j) => v - a[j]);
		const n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]];
		for (const v of [a, b, c]) { const k = key(v), s = sum.get(k) ?? [0, 0, 0]; sum.set(k, s.map((x, j) => x + n[j])); }
	}
	const out = new Float32Array(pos.getCount() * 3);
	for (let i = 0; i < pos.getCount(); i++) { const n = sum.get(key(P(i))) ?? [0, 1, 0], l = Math.hypot(...n) || 1; out.set(n.map(x => x / l), i * 3); }
	p.setAttribute('NORMAL', doc.createAccessor().setType('VEC3').setArray(out).setBuffer(doc.getRoot().listBuffers()[0]));
}
const count = doc => doc.getRoot().listMeshes().reduce((n, m) => n + m.listPrimitives().reduce((k, p) => k + (p.getIndices() ?? p.getAttribute('POSITION')).getCount() / 3, 0), 0);

// A skeleton can hold its skin at another size than the bare mesh has, so the
// model is measured as it stands at the start of its first clip.
const mul = (a, b) => { const o = Array(16).fill(0); for (let c = 0; c < 4; c++) for (let r = 0; r < 4; r++) for (let k = 0; k < 4; k++) o[c * 4 + r] += a[k * 4 + r] * b[c * 4 + k]; return o; };
const at = (m, v) => [0, 1, 2].map(r => m[r] * v[0] + m[4 + r] * v[1] + m[8 + r] * v[2] + m[12 + r]);
function bounds(doc, scene, clip, t = 0) {
	if (!clip) return getBounds(scene);
	const was = new Map([...new Set(clip.listChannels().map(c => c.getTargetNode()).filter(n => n))].map(n => [n, [n.getTranslation(), n.getRotation(), n.getScale()]]));
	pose(clip, t);
	const b = { min: [1e9, 1e9, 1e9], max: [-1e9, -1e9, -1e9] };
	scene.traverse(n => {
		if (!n.getMesh()) return;
		const sk = n.getSkin();
		const inv = sk?.getInverseBindMatrices();
		const J = sk ? sk.listJoints().map((j, i) => inv ? mul(j.getWorldMatrix(), inv.getElement(i, [])) : j.getWorldMatrix()) : null;
		const w = n.getWorldMatrix();
		for (const p of n.getMesh().listPrimitives()) {
			const P = p.getAttribute('POSITION'), ji = p.getAttribute('JOINTS_0'), jw = p.getAttribute('WEIGHTS_0');
			for (let i = 0; i < P.getCount(); i += Math.ceil(P.getCount() / 4000)) {
				const v = P.getElement(i, []);
				let q = [0, 0, 0];
				if (J && ji) { const a = ji.getElement(i, []), k = jw.getElement(i, []); a.forEach((x, y) => { if (k[y]) { const r = at(J[x], v); q = q.map((c, d) => c + r[d] * k[y]); } }); } else q = at(w, v);
				q.forEach((c, d) => { b.min[d] = Math.min(b.min[d], c); b.max[d] = Math.max(b.max[d], c); });
			}
		}
	});
	for (const [n, [t, r, k]] of was) n.setTranslation(t).setRotation(r).setScale(k);
	return b;
}

for (const [name, s] of Object.entries(SPECS)) {
	const path = `${out}/${s.clips || s.make ? 'creatures' : 'things'}/${name}.glb`;
	if (only.length ? !only.includes(name) : fs.existsSync(path)) continue;
	const from = s.file ? `${out}/../../${s.file}` : `${src}/${s.id}/src.glb`;
	if (!fs.existsSync(from)) { console.log('MISSING', name, from); continue; }
	const doc = await io.read(from);
	const root = doc.getRoot();
	const scene = root.getDefaultScene() ?? root.listScenes()[0];
	const bad = n => (s.drop ?? []).some(d => (n ?? '').startsWith(d));
	for (const n of root.listNodes()) if (bad(n.getName()) && n.getMesh()) n.setMesh(null);
	for (const m of root.listMeshes()) for (const p of m.listPrimitives())
		if (bad(m.getName()) || bad(p.getMaterial()?.getName()) || p.getMode() !== 4) p.dispose();
	for (const m of root.listMeshes()) if (!m.listPrimitives().length) m.dispose();
	for (const x of [...root.listCameras()]) x.dispose();
	const want = Object.entries(s.clips ?? {});
	const all = root.listAnimations();
	for (const [now, was] of want) if (!all.some(a => a.getName() === was)) console.log('NO CLIP', name, was, all.map(a => a.getName()).slice(0, 30).join(', '));
	for (const a of all) {
		const w = want.find(([, was]) => was === a.getName());
		if (w) a.setName(w[0]); else { a.listChannels().forEach(c => c.dispose()); a.listSamplers().forEach(c => c.dispose()); a.dispose(); }
	}
	for (const m of root.listMaterials()) {
		const p = s.paint?.[m.getName()] ?? s.paint?.['*'];
		if (p) {
			if (!p.keep) m.setBaseColorTexture(null);
			if (p.color) m.setBaseColorFactor([...p.color, 1]);
			if (p.metal !== undefined) m.setMetallicFactor(p.metal).setMetallicRoughnessTexture(null);
			if (p.rough !== undefined) m.setRoughnessFactor(p.rough);
		}
		if (s.solid) m.setAlphaMode('OPAQUE');
	}
	const alive = want.length || s.make;
	if (s.dropjoints) cutJoints(doc, s.dropjoints);
	if (s.dye) await dye(doc, s.dye);
	if (!alive || s.spine) for (const k of root.listSkins()) k.dispose();
	// a model without clips becomes one still mesh for each material
	if (!alive || s.spine) await doc.transform(prune(), dequantize(), flatten(), join({ keepNamed: false }));
	const before = count(doc);
	if (s.soft) for (const p of prims(doc)) for (const a of ['NORMAL', 'TANGENT', 'TEXCOORD_1', 'TEXCOORD_2']) p.setAttribute(a, null);
	await doc.transform(dedup(), prune(), dequantize(), weld());
	const ratio = Math.min(1, (s.tris ?? 8000) / before);
	if (ratio < 0.95) await doc.transform(simplify({ simplifier: MeshoptSimplifier, ratio, error: s.error ?? 0.02, lockBorder: false }));
	if (s.soft) prims(doc).forEach(p => smooth(doc, p));
	const tex = s.tex ?? 1024;
	await doc.transform(metalRough()); // the old shiny/dull way of colouring gold does not reach the game
	await pictures(doc, tex);
	// turned, sized and stood on the ground by nodes above everything
	const kids = scene.listChildren();
	const tip = doc.createNode('tip').setRotation(quat([1, 0, 0], s.tip?.[0] ?? 0));
	const tilt = doc.createNode('tilt').setRotation(quat([0, 0, 1], s.tip?.[1] ?? 0)).addChild(tip);
	const turn = doc.createNode('turn').setRotation(quat([0, 1, 0], s.turn ?? 0)).addChild(tilt);
	kids.forEach(k => tip.addChild(k));
	const base = doc.createNode('base').addChild(turn);
	const face = doc.createNode('face').addChild(base);
	scene.addChild(face);
	const ax = 'xyz'.indexOf(s.size[0]);
	const fit = (clip, t) => {
		const b = bounds(doc, scene, clip, t), was = base.getScale()[0], at = base.getTranslation();
		const k = was * s.size[1] / (b.max[ax] - b.min[ax]);
		const mid = i => (at[i] - (b.min[i] + b.max[i]) / 2) * k / was;
		base.setScale([k, k, k]).setTranslation([mid(0), s.mid ? mid(1) : (at[1] - b.min[1]) * k / was - (s.sink ?? 0), mid(2)]);
		return b;
	};
	const first = root.listAnimations().find(a => a.getName() === want[0]?.[0]);
	fit(first, s.at ?? 0);
	if (s.spine) spine(doc, face, s.spine);
	let speeds = {};
	if (alive) {
		speeds = moves(doc, s, face);
		const main = Object.keys(s.make ?? {}).concat(want.map(w => w[0]))[0];
		if (!s.spine) fit(root.listAnimations().find(a => a.getName() === (s.main ?? main)), 0);
		await doc.transform(resample());
	}
	if (s.stamp) await stamp(doc, s.stamp);
	if (s.coat) coat(doc, scene, s.coat);
	const b = bounds(doc, scene, root.listAnimations().find(a => a.getName() === s.main) ?? root.listAnimations()[0]);
	const tall = b.max[1] - b.min[1];
	if (alive) {
		const file = `${out}/creatures/creatures.json`, table = fs.existsSync(file) ? JSON.parse(fs.readFileSync(file)) : {};
		const clips = {};
		for (const a of root.listAnimations()) {
			const n = a.getName(), L = length(a);
			const went = (speeds[n] > 0.3 && speeds[n]) || (/^(walk|trot|run|sprint|sneak|sniff|charge|forward)$/.test(n) ? pace(a, tall, s.sideways?.includes(n) ? 0 : 2) : 0);
			const lows = [0, 0.25, 0.5, 0.75].map(k => bounds(doc, scene, a, L * k).min[1]);
			clips[n] = { seconds: +L.toFixed(2), speed: +went.toFixed(2), low: +Math.min(...lows).toFixed(2) };
		}
		table[name] = { size: b.max.map((v, i) => +(v - b.min[i]).toFixed(2)), clips };
		fs.writeFileSync(file, JSON.stringify(Object.fromEntries(Object.entries(table).sort()), null, 1));
		console.log(name, JSON.stringify(clips).replaceAll('"', ''));
	}
	await doc.transform(prune(), unpartition());
	await io.write(path, doc);
	const z = b.max.map((v, i) => ((v - b.min[i])).toFixed(2));
	console.log('OK', name, 'triangles', Math.round(before), '->', Math.round(count(doc)), 'size', z.join(' x '), 'materials', root.listMaterials().length, (fs.statSync(path).size >> 10) + ' KB', root.listAnimations().map(a => a.getName()).join(','));
}
