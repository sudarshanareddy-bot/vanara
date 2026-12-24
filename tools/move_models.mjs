// Movements for the models that tools/prepare_models.mjs makes: cuts long takes into
// clips, keeps an animal on its spot, calms wings that swing too far, and writes new
// movements for skeletons that came without any. Settings (in tools/models.json):
//
//   make   {clip: {...}} with any of
//     from    the clip it is made from (its new name in "clips"), or "rest" for the bare skeleton,
//             or "bind" for the pose the skin was fitted in (most four-legged animals stand in it)
//     t       [start, end] seconds of it; hold: seconds, to stay in the pose at the start of t
//     back    true plays it backwards;  speed: 1.5 = quicker
//     calm    how much of the swing is left, 0 to 1: a number for all bones, or {part of bone name: number}
//     seam    seconds at the end that melt into the beginning, so that a cut goes round without a jerk
//     turn    [x, y, z] degrees: stands the whole model another way in this clip;  lift: metres
//     sway    [{bone, axis, deg, add, cycles, lag, phase, mirror}]: turns bones (part of the name, or a list)
//             about an axis of the finished model (x = its left, y = up, z = ahead). add = a steady turn, lag = how many
//             cycles later each next bone of the list follows, mirror = bones on the other side turn the other way
//   spine  [bottom, top] metres and how many bones: gives an upright still model a chain of bones
// Clips named "all" are only there to be cut, and are left out of the result.
const TAU = Math.PI * 2, FPS = 30;
const qmul = (a, b) => [a[3] * b[0] + a[0] * b[3] + a[1] * b[2] - a[2] * b[1], a[3] * b[1] - a[0] * b[2] + a[1] * b[3] + a[2] * b[0], a[3] * b[2] + a[0] * b[1] - a[1] * b[0] + a[2] * b[3], a[3] * b[3] - a[0] * b[0] - a[1] * b[1] - a[2] * b[2]];
const conj = q => [-q[0], -q[1], -q[2], q[3]];
const norm = q => { const l = Math.hypot(...q) || 1; return q.map(x => x / l); };
export const quat = (axis, deg) => { const l = Math.hypot(...axis), a = deg * Math.PI / 360, s = Math.sin(a) / l; return [axis[0] * s, axis[1] * s, axis[2] * s, Math.cos(a)]; };
const spin = (q, v) => qmul(qmul(q, [...v, 0]), conj(q)).slice(0, 3);
const mix = (a, b, k) => a.map((x, i) => x + (b[i] - x) * k);
function slerp(a, b, k) {
	let d = a.reduce((s, x, i) => s + x * b[i], 0);
	if (d < 0) { b = b.map(x => -x); d = -d; }
	if (d > 0.9995) return norm(mix(a, b, k));
	const w = Math.acos(d), s = Math.sin(w);
	return a.map((x, i) => (x * Math.sin((1 - k) * w) + b[i] * Math.sin(k * w)) / s);
}
const blend = (path, a, b, k) => path === 'rotation' ? slerp(a, b, k) : mix(a, b, k);
const GET = { translation: 'getTranslation', rotation: 'getRotation', scale: 'getScale' };
const SET = { translation: 'setTranslation', rotation: 'setRotation', scale: 'setScale' };

export function sample(channel, t) {
	const s = channel.getSampler(), I = s.getInput(), O = s.getOutput(), n = I.getCount(), path = channel.getTargetPath();
	const cubic = s.getInterpolation() === 'CUBICSPLINE';
	const v = i => O.getElement(cubic ? i * 3 + 1 : i, []);
	if (t <= I.getScalar(0)) return v(0);
	if (t >= I.getScalar(n - 1)) return v(n - 1);
	let lo = 0, hi = n - 1;
	while (hi - lo > 1) { const m = (lo + hi) >> 1; if (I.getScalar(m) <= t) lo = m; else hi = m; }
	if (s.getInterpolation() === 'STEP') return v(lo);
	const a = I.getScalar(lo), b = I.getScalar(hi);
	return blend(path, v(lo), v(hi), (t - a) / (b - a));
}
const tracks = clip => (clip?.listChannels() ?? []).filter(c => c.getTargetNode() && c.getTargetPath() !== 'weights');
export const length = clip => Math.max(0, ...clip.listSamplers().map(s => s.getInput().getMax([])[0]));
export function pose(clip, t) { for (const c of tracks(clip)) c.getTargetNode()[SET[c.getTargetPath()]](sample(c, t)); }
const depth = n => { let d = 0; while ((n = n.getParentNode())) d++; return d; };

export function kill(clip) { clip.listChannels().forEach(c => c.dispose()); clip.listSamplers().forEach(s => s.dispose()); clip.dispose(); }

// Works out one clip as a table of poses and writes it to the document.
function bake(doc, name, m, clips, nodes) {
	const src = m.from === 'rest' || m.from === 'bind' ? null : clips.get(m.from ?? name);
	const T = tracks(src);
	const [t0, t1] = m.t ?? [0, src ? length(src) : 0];
	const len = (m.hold ?? (t1 - t0)) / (m.speed ?? 1);
	const N = Math.max(2, Math.round(len * FPS) + 1);
	const key = new Map(); // "node path" -> {node, path, v: [value for each frame]}
	const put = (node, path) => { const k = doc.getGraph && nodes.indexOf(node) + path; if (!key.has(k)) key.set(k, { node, path, v: [] }); return key.get(k); };
	const when = u => m.hold ? t0 : m.back ? t1 - u * (t1 - t0) : t0 + u * (t1 - t0);
	for (const c of T) {
		const K = put(c.getTargetNode(), c.getTargetPath());
		for (let i = 0; i < N; i++) K.v.push(sample(c, when(i / (N - 1))));
	}
	if (m.calm !== undefined) for (const K of key.values()) {
		if (K.path !== 'rotation') continue;
		const f = typeof m.calm === 'number' ? m.calm : Object.entries(m.calm).find(([b]) => K.node.getName().includes(b))?.[1];
		if (f === undefined) continue;
		const mid = norm(K.v.reduce((s, q) => { const g = q[0] * K.v[0][0] + q[1] * K.v[0][1] + q[2] * K.v[0][2] + q[3] * K.v[0][3] < 0 ? -1 : 1; return s.map((x, j) => x + g * q[j]); }, [0, 0, 0, 0]));
		K.v = K.v.map(q => slerp(mid, q, f));
	}
	if (m.from === 'bind') for (const [n, [t, r, k]] of bindPose(doc, m.apart)) {
		put(n, 'translation').v = Array(N).fill(t);
		put(n, 'rotation').v = Array(N).fill(norm(r));
		put(n, 'scale').v = Array(N).fill(k);
	}
	const rest = new Map(nodes.map(n => [n, [n.getTranslation(), n.getRotation(), n.getScale()]]));
	const stand = i => { for (const K of key.values()) K.node[SET[K.path]](K.v[i]); };
	// It must stay on its spot: the way it goes is taken out, and remembered as its speed.
	let gone = 0;
	if (m.drift !== true) {
		const movers = [...key.values()].filter(K => K.path === 'translation').sort((a, b) => depth(a.node) - depth(b.node));
		const place = i => { stand(i); return movers.map(K => K.node.getWorldTranslation()); };
		const a = place(0), b = place(N - 1);
		const j = movers.findIndex((K, i) => Math.hypot(b[i][0] - a[i][0], b[i][2] - a[i][2]) > (m.far ?? 0.12));
		if (j >= 0) {
			const K = movers[j], d = [b[j][0] - a[j][0], 0, b[j][2] - a[j][2]];
			gone = Math.hypot(...d) / len;
			for (let i = 0; i < N; i++) {
				stand(i);
				const p = K.node.getParentNode(), k = i / (N - 1);
				if (!p) continue;
				const s = p.getWorldScale(), r = conj(p.getWorldRotation());
				K.v[i] = K.v[i].map((x, c) => x - spin(r, d.map(y => y * k))[c] / s[c]);
			}
		}
	}
	if (m.seam) {
		const w = Math.min(N - 2, Math.round(m.seam * FPS));
		for (const K of key.values()) {
			const c = T.find(c => c.getTargetNode() === K.node && c.getTargetPath() === K.path);
			for (let i = 0; i < w; i++) {
				const k = (i + 1) / w, e = k * k * (3 - 2 * k), before = t0 - (w - 1 - i) / FPS;
				const lead = gone || m.calm !== undefined || m.back || !c || before < 0 ? K.v[0] : sample(c, before);
				K.v[N - w + i] = blend(K.path, K.v[N - w + i], lead, e);
			}
		}
	}
	for (const s of m.sway ?? []) {
		const names = [].concat(s.bone);
		const bones = names.flatMap(b => nodes.filter(n => n.getName().startsWith(b) || (b.startsWith('*') && n.getName().includes(b.slice(1)))));
		if (!bones.length) console.log('NO BONE', name, s.bone);
		bones.forEach((n, j) => {
			const K = put(n, 'rotation');
			if (!K.v.length) K.v = Array(N).fill(rest.get(n)[1]);
			for (let i = 0; i < N; i++) {
				for (const [x, r] of rest) if (n !== x) x.setRotation(r[1]);
				stand(i);
				const side = s.mirror && n.getWorldTranslation()[0] < 0 ? -1 : 1;
				const u = i / (N - 1);
				const deg = side * ((s.add ?? 0) + (s.deg ?? 0) * Math.sin(TAU * ((s.cycles ?? 1) * u + (s.phase ?? 0) - (s.lag ?? 0) * j)));
				const P = n.getParentNode()?.getWorldRotation() ?? [0, 0, 0, 1];
				K.v[i] = norm(qmul(qmul(qmul(conj(P), quat(s.axis, deg)), P), K.v[i]));
			}
			K.v = [...K.v];
		});
	}
	for (const [n, [t, r, k]] of rest) n.setTranslation(t).setRotation(r).setScale(k);
	return { name, len: (N - 1) / FPS, N, key: [...key.values()], gone, turn: m.turn, lift: m.lift };
}

// Where each bone stood when the skin was fitted: [bone, its place, turn and size under its parent].
// apart: [[x, y, z], ...] metres, to move each skin (one for each horse of a team) to its place.
function bindPose(doc, apart = []) {
	const out = [];
	for (const [at, skin] of doc.getRoot().listSkins().entries()) {
		const J = skin.listJoints(), ib = skin.getInverseBindMatrices();
		const own = new Map(J.map((j, i) => [j, invert(ib.getElement(i, []))]));
		const home = mul(J[0].getWorldMatrix(), ib.getElement(0, [])); // the skin's space in the scene
		(apart[at] ?? []).forEach((d, i) => { home[12 + i] += d; });
		for (const j of J) {
			const up = j.getParentNode();
			const world = own.has(up) ? own.get(up) : mul(invert(home), up.getWorldMatrix());
			out.push([j, take(mul(invert(world), own.get(j)))]);
		}
	}
	return out;
}
const mul = (a, b) => Array.from({ length: 16 }, (_, i) => [0, 1, 2, 3].reduce((s, k) => s + a[k * 4 + i % 4] * b[(i >> 2) * 4 + k], 0));
function invert(m) { // of a turned, moved and sized frame
	const [a, b, c, , d, e, f, , g, h, i, , x, y, z] = m;
	const A = e * i - f * h, B = f * g - d * i, C = d * h - e * g, D = a * A + b * B + c * C;
	const r = [A / D, (c * h - b * i) / D, (b * f - c * e) / D, B / D, (a * i - c * g) / D, (c * d - a * f) / D, C / D, (b * g - a * h) / D, (a * e - b * d) / D];
	return [r[0], r[1], r[2], 0, r[3], r[4], r[5], 0, r[6], r[7], r[8], 0, ...[0, 1, 2].map(k => -(x * r[k] + y * r[k + 3] + z * r[k + 6])), 1];
}
function take(m) { // place, turn, size
	const k = [0, 4, 8].map(i => Math.hypot(m[i], m[i + 1], m[i + 2]));
	const R = (r, c) => m[c * 4 + r] / k[c];
	const t = R(0, 0) + R(1, 1) + R(2, 2);
	let q;
	if (t > 0) { const s = Math.sqrt(t + 1) * 2; q = [(R(2, 1) - R(1, 2)) / s, (R(0, 2) - R(2, 0)) / s, (R(1, 0) - R(0, 1)) / s, s / 4]; }
	else if (R(0, 0) > R(1, 1) && R(0, 0) > R(2, 2)) { const s = Math.sqrt(1 + R(0, 0) - R(1, 1) - R(2, 2)) * 2; q = [s / 4, (R(0, 1) + R(1, 0)) / s, (R(0, 2) + R(2, 0)) / s, (R(2, 1) - R(1, 2)) / s]; }
	else if (R(1, 1) > R(2, 2)) { const s = Math.sqrt(1 + R(1, 1) - R(0, 0) - R(2, 2)) * 2; q = [(R(0, 1) + R(1, 0)) / s, s / 4, (R(1, 2) + R(2, 1)) / s, (R(0, 2) - R(2, 0)) / s]; }
	else { const s = Math.sqrt(1 + R(2, 2) - R(0, 0) - R(1, 1)) * 2; q = [(R(0, 2) + R(2, 0)) / s, (R(1, 2) + R(2, 1)) / s, s / 4, (R(1, 0) - R(0, 1)) / s]; }
	return [[m[12], m[13], m[14]], q, k];
}

function write(doc, b, face) {
	const buf = doc.getRoot().listBuffers()[0];
	const a = doc.createAnimation(b.name);
	const input = doc.createAccessor().setType('SCALAR').setBuffer(buf).setArray(Float32Array.from({ length: b.N }, (_, i) => i / FPS));
	const track = (node, path, v) => {
		for (let i = 1; path === 'rotation' && i < v.length; i++) if (v[i].reduce((s, x, j) => s + x * v[i - 1][j], 0) < 0) v[i] = v[i].map(x => -x);
		const out = doc.createAccessor().setType(path === 'rotation' ? 'VEC4' : 'VEC3').setBuffer(buf).setArray(Float32Array.from(v.flat()));
		const s = doc.createAnimationSampler().setInput(input).setOutput(out).setInterpolation('LINEAR');
		a.addSampler(s).addChannel(doc.createAnimationChannel().setTargetNode(node).setTargetPath(path).setSampler(s));
	};
	for (const K of b.key) track(K.node, K.path, K.v);
	if (face) {
		const r = b.turn ?? [0, 0, 0];
		track(face, 'rotation', Array(b.N).fill(qmul(quat([0, 1, 0], r[1]), qmul(quat([1, 0, 0], r[0]), quat([0, 0, 1], r[2])))));
		track(face, 'translation', Array(b.N).fill([0, b.lift ?? 0, 0]));
	}
	return a;
}

// Turns the downloaded clips into the wanted ones. Returns {clip: metres a second it moved by itself}.
export function moves(doc, s, face) {
	const root = doc.getRoot(), nodes = root.listNodes();
	const clips = new Map(root.listAnimations().map(a => [a.getName(), a]));
	const want = { ...Object.fromEntries([...clips.keys()].filter(k => k !== 'all').map(k => [k, {}])), ...(s.make ?? {}) };
	const turned = Object.values(want).some(m => m.turn || m.lift);
	const done = Object.entries(want).map(([name, m]) => bake(doc, name, m, clips, nodes));
	const out = {};
	for (const b of done) {
		out[b.name] = b.gone;
		const plain = !(s.make ?? {})[b.name] && !b.gone && !turned;
		if (plain) continue;
		if (clips.has(b.name)) { kill(clips.get(b.name)); clips.delete(b.name); }
		write(doc, b, turned ? face : null);
	}
	if (clips.has('all')) kill(clips.get('all'));
	return out;
}

// How fast the ground goes by under its feet, so that the game can move it without sliding:
// the speed backwards of whatever foot bone is lowest.
export function pace(clip, tall, along = 2) {
	const nodes = [...new Set(tracks(clip).map(c => c.getTargetNode()))];
	const L = length(clip), N = 40, y = [], z = [];
	for (let i = 0; i <= N; i++) { pose(clip, L * i / N); const w = nodes.map(n => n.getWorldTranslation()); y.push(w.map(p => p[1])); z.push(w.map(p => p[along])); }
	const v = [];
	nodes.forEach((_, j) => {
		const low = Math.min(...y.map(r => r[j])), high = Math.max(...y.map(r => r[j]));
		if (low > tall * 0.12 || high - low < tall * 0.03) return;
		for (let i = 1; i <= N; i++) if (Math.max(y[i][j], y[i - 1][j]) < low + (high - low) * 0.12) v.push((z[i - 1][j] - z[i][j]) / (L / N));
	});
	const way = along === 2 || v.reduce((s, x) => s + x, 0) > 0 ? 1 : -1;
	const up = v.map(x => x * way).filter(x => x > 0).sort((a, b) => a - b);
	return up.length ? up[Math.floor(up.length * 0.6)] : 0;
}

// An upright still thing gets a chain of bones, so that it can bend.
export function spine(doc, scene, [y0, y1, n]) {
	const joints = [];
	for (let i = 0; i < n; i++) {
		const j = doc.createNode('spine' + i).setTranslation([0, i ? (y1 - y0) / (n - 1) : y0, 0]);
		if (i) joints[i - 1].addChild(j); else scene.addChild(j);
		joints.push(j);
	}
	const buf = doc.getRoot().listBuffers()[0], skin = doc.createSkin('spine').setSkeleton(joints[0]);
	joints.forEach(j => skin.addJoint(j));
	skin.setInverseBindMatrices(doc.createAccessor().setType('MAT4').setBuffer(buf).setArray(Float32Array.from(joints.flatMap((_, i) => [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, -(y0 + i * (y1 - y0) / (n - 1)), 0, 1]))));
	for (const node of doc.getRoot().listNodes()) {
		if (!node.getMesh()) continue;
		// a skin pays no heed to the nodes above it, so their size and turn go into the corners
		const m = node.getWorldMatrix(), r = node.getWorldRotation();
		for (const p of node.getMesh().listPrimitives()) {
			for (const [a, f] of [['POSITION', v => [0, 1, 2].map(i => m[i] * v[0] + m[4 + i] * v[1] + m[8 + i] * v[2] + m[12 + i])], ['NORMAL', v => spin(r, v)], ['TANGENT', v => [...spin(r, v.slice(0, 3)), v[3]]]]) {
				const A = p.getAttribute(a);
				if (!A) continue;
				const out = new Float32Array(A.getCount() * A.getElementSize());
				for (let i = 0; i < A.getCount(); i++) out.set(f(A.getElement(i, [])), i * A.getElementSize());
				p.setAttribute(a, doc.createAccessor().setType(A.getType()).setBuffer(buf).setArray(out));
			}
		}
		for (const p of node.getMesh().listPrimitives()) {
			const P = p.getAttribute('POSITION'), c = P.getCount(), J = new Uint16Array(c * 4), W = new Float32Array(c * 4);
			for (let i = 0; i < c; i++) {
				const f = Math.min(n - 1.001, Math.max(0, (P.getElement(i, [])[1] - y0) / (y1 - y0) * (n - 1))), a = Math.floor(f), k = f - a, e = k * k * (3 - 2 * k);
				J.set([a, a + 1, 0, 0], i * 4); W.set([1 - e, e, 0, 0], i * 4);
			}
			p.setAttribute('JOINTS_0', doc.createAccessor().setType('VEC4').setBuffer(buf).setArray(J)).setAttribute('WEIGHTS_0', doc.createAccessor().setType('VEC4').setBuffer(buf).setArray(W));
		}
		node.setSkin(skin);
	}
}
