class_name SliceGait
extends RefCounted
## Makes a walk or a run out of a person's own measures: how long his step is, how he rolls,
## leans and swings his arms. While a foot carries him it goes back exactly as fast as he
## goes forward, so at `pace` it does not slide. Gives moments for slice/anim/forge.gd.

const KEYS := 24

## pace: metres a second (of a man of 1.8 m)   round: seconds for two steps   carry: share of the round a foot is on the ground
## wide: half the distance between the feet    out: toes turned out   lift: how high a foot is carried   kick: heel up behind, degrees
## strike: toes up when the heel comes down    push: heel up when the foot leaves
## front: how much of a step lies before the hips, 0..1 (a runner's foot comes down nearly under him)
## low: how far the hips are below standing    bob: up and down   roll: from side to side
## twist: hips turning with the step           chest: turning against them   tilt: the free side of the hips sinks
## lean: forward   bend: the chest over the hips   nod: where he looks (down +)   late: how much arms and chest come after, 0..0.2
## arm: [out, up, fore, swing, lift] of the hands from the shoulders   re, le: elbows
## left, right: what is different for that leg alone (a lame one); right_at: when the right foot comes down, 0.5 is even
## also: a function (share of the round, moment) that has the last word
const PLAIN := {"pace": 1.4, "round": 1.1, "carry": 0.62, "wide": 0.10, "out": 8.0, "lift": 0.08, "kick": 25.0, "strike": 18.0, "push": 42.0,
	"front": 0.5, "low": 0.035, "bob": 0.018, "roll": 0.022, "twist": 7.0, "chest": 6.0, "tilt": 3.0, "lean": 3.0, "bend": 2.0, "nod": 2.0, "late": 0.05,
	"arm": [0.33, -0.56, 0.06, 0.20, 0.05], "re": [-0.7, -0.2, -0.8], "le": [0.7, -0.2, -0.8], "op": [0.7, 0.7], "with": {}}


static func make(how: Dictionary) -> Dictionary:
	var p := PLAIN.merged(how, true)
	var t: float = p.round
	var step: float = p.pace * t * p.carry
	var run: bool = p.carry < 0.5
	var mid: float = p.carry * 0.5
	var at := []
	for i in KEYS:
		var u := float(i) / KEYS
		var m := {}
		m.lf = _foot(p, u, step, 1.0) if not p.has("left") else _foot(p.merged(p.left, true), u, p.pace * t * float(p.left.get("carry", p.carry)), 1.0)
		var ru: float = u + 1.0 - float(p.get("right_at", 0.5))
		m.rf = _foot(p, ru, step, -1.0) if not p.has("right") else _foot(p.merged(p.right, true), ru, p.pace * t * float(p.right.get("carry", p.carry)), -1.0)
		# a walker is highest over the standing foot, a runner lowest
		var bob := cos(2.0 * TAU * (u - mid)) * (-1.0 if run else 1.0)
		var over := cos(TAU * (u - mid)) # +1 while the left foot carries
		var ahead := cos(TAU * u) # +1 when the left foot is in front
		var after := cos(TAU * (u - float(p.late)))
		m.hip = [over * p.roll, -p.low + bob * p.bob, 0.012 * sin(2.0 * TAU * (u - 0.1))]
		m.hr = [-ahead * p.twist, p.lean + bob * (-1.5 if run else 0.8), over * p.tilt]
		m.cr = [after * (p.chest + p.twist), p.bend - cos(2.0 * TAU * (u - mid - p.late)) * 1.5, -cos(TAU * (u - mid - p.late)) * p.tilt * 1.5]
		m.look = [0.0, p.nod + sin(2.0 * TAU * (u - p.late)) * 0.8]
		var a: Array = p.arm
		for s in ["rh", "lh"]:
			var w: float = after if s == "rh" else -after
			var fore := maxf(w, 0.0)
			m[s] = [(a[0] - fore * 0.08) * (-1.0 if s == "rh" else 1.0), a[1] + fore * a[4] + maxf(-w, 0.0) * a[4] * 0.4, a[2] + w * a[3], 0.0]
		if i == 0:
			m.merge({"re": p.re, "le": p.le, "op": p.op, "free": [1.0], "rk": [-0.18, 0, 1], "lk": [0.18, 0, 1]})
		for c in p.with: # a hand that does something else: [value] or a function of the round
			m[c] = p.with[c].call(u) if p.with[c] is Callable else p.with[c]
		if p.has("also"):
			p.also.call(u, m)
		at.append([u * t, m])
	return {"loop": t, "at": at, "pace": p.pace}


## Where a foot is: across, fore, turned out, up, heel up.
static func _foot(p: Dictionary, u: float, step: float, side: float) -> Array:
	u = fposmod(u, 1.0)
	var z := 0.0
	var up := 0.0
	var heel := 0.0
	var carry: float = p.carry
	if u < carry:
		var k := u / carry
		z = step * (p.front - k)
		if k < 0.18:
			heel = -p.strike * (1.0 - k / 0.18)
		elif k > 0.55:
			heel = p.push * pow((k - 0.55) / 0.45, 1.6)
	else:
		var k := (u - carry) / (1.0 - carry)
		var back: float = -p.pace * p.round * (1.0 - carry) # how fast it leaves and how fast it comes down
		var k2 := k * k
		var k3 := k2 * k
		z = (2 * k3 - 3 * k2 + 1) * -step * (1.0 - p.front) + (k3 - 2 * k2 + k) * back * 0.6 + (-2 * k3 + 3 * k2) * step * p.front + (k3 - k2) * back * 0.6
		up = p.lift * sin(PI * pow(k, 0.8))
		heel = lerpf(p.push, p.kick, smoothstep(0.0, 0.35, k)) if k < 0.35 else lerpf(p.kick, -p.strike, smoothstep(0.35, 0.95, k))
	if heel < 0.0: # on the heel: the ball of the foot is up
		up += 0.18 * sin(deg_to_rad(-heel))
	return [p.wide * side, z, p.out * side, up, heel]
