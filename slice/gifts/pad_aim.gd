class_name SlicePadAim
extends RefCounted
## Aiming a god's power with a gamepad: the right stick moves a spot over the
## land, freely, as far as the power reaches, and it stays where he left it.
## It also knows what a quick press should go to when he does not aim at all:
## the nearest foe, or the thing this power is plainly meant for.

const NEVER := Vector3.INF
## Which puzzle pieces a power is for (pieces.gd), and which it can still do something to.
const FOR := {
	"surya": ["veil", "spring", "sunstone", "mirror"], "indra": ["pillar"], "vayu": ["mill", "smoke", "boat"],
	"agni": ["fire"], "ashvins": ["plate"], "varuna": ["basin", "bed", "root"],
}

var lv: SliceLevel
var on := false ## is he moving the spot just now?
var far := 10.0
var off := Vector3.ZERO ## from him to the spot
var pinned := NEVER ## a quick press goes here, for this one moment
var what := "" ## what a quick press chose, for the checks


func _init(level: SliceLevel) -> void:
	lv = level


## In a stretch seen from the side the stick moves the spot up and down, not to and fro.
func _side_on() -> bool:
	return not lv.views.now.is_empty() and lv.views.now.line and float(lv.views.now.tilt) <= 25.0


func start(reach: float, first := NEVER) -> void:
	on = true
	far = reach
	var h := lv.hero
	off = (first - h.position) if first != NEVER else h.forward() * minf(reach * 0.5, 5.0)
	if not _side_on():
		off.y = 0.0
	off = off.limit_length(far)


func stop() -> void:
	on = false


## A light touch creeps, a full push crosses the whole reach in about a second.
func move(real: float) -> void:
	var rs := SliceKeys.look_stick()
	var push := rs * rs.length() * clampf(far * 1.3, 9.0, 20.0) * SliceKeys.aim_speed * minf(real, 0.05)
	off += lv.views.right() * push.x + (Vector3.UP if _side_on() else lv.views.ahead()) * -push.y
	off = off.limit_length(far)


func at() -> Vector3:
	return pinned if pinned != NEVER else lv.hero.position + off


func pointing() -> bool:
	return on or pinned != NEVER


## The ground (or stone, or water) at the spot.
func ground(top: Callable) -> Vector3:
	var p := at()
	if on and _side_on():
		return Vector3(p.x, maxf(lv.world.floor_at(p + Vector3(0, 0.5, 0), 0.5, false).y, maxf(SliceCountry.WATER, lv.gifts.aim.gap(p) if lv.gifts is SlicePowers else -INF)), p.z)
	return top.call(p)


# ------------------------------------------------------------------ a press without aiming
## Where this power should go by itself. What he looks at counts for more than what is behind him.
func best(id: String, reach: float) -> Vector3:
	var h := lv.hero
	what = ""
	if lv.mark.on() and lv.mark.foe.position.distance_to(h.position) < reach + 1.0:
		what = "marked"
		return lv.mark.foe.position
	var least := INF
	var out := NEVER
	var look := h.forward()
	var st := h._stick()
	if st.length() > 0.3:
		look = lv.views.way(st).normalized()
	for q in _things(id, reach) + _foes(reach):
		var to: Vector3 = (q[0] - h.position) * Vector3(1, 0, 1)
		if to.length() > reach + 0.8:
			continue
		var turned := look.angle_to(to) if to.length() > 0.5 else 0.0
		var cost := (to.length() + 1.0) * (1.0 + turned * 0.75)
		if cost < least:
			least = cost
			out = q[0]
			what = q[1]
	return out


func _foes(reach: float) -> Array:
	var out := []
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and d.visible and not d.state in ["dormant", "emerge", "blink"] and absf(d.position.y - lv.hero.position.y) < 6.0 and d.position.distance_to(lv.hero.position) - d.radius < reach:
			out.append([d.position, "foe"])
	return out


## Only what this power would still change. One that is done already is passed by.
func _things(id: String, reach: float) -> Array:
	var out := []
	for m in lv.missions:
		if not m.done and not m.waits():
			for p in m.gift_spots(id):
				out.append([p, "step"])
	for x in lv.extras:
		for p in x.gift_spots(id):
			out.append([p, "step"])
	if lv.gifts is SlicePowers and lv.gifts.ways.has(id):
		for p in lv.gifts.ways[id].own_spots():
			out.append([p, "step"])
	var s: SlicePieces = lv.pieces
	if s == null:
		return out
	for p in s.list:
		if not p.kind in FOR.get(id, []) or absf(p.at.y - lv.hero.position.y) > 6.0:
			continue
		var here: Vector3 = p.at
		match p.kind:
			"veil":
				if p.box == null or p.goes:
					continue
			"spring":
				if p.clean > 0.1 or p.goes or p.has("cover") and p.lid <= 0.6:
					continue
			"sunstone":
				if p.lit > 0.0:
					continue
			"mirror": # only one that sends the light on to something
				if not _leads(s, p):
					continue
			"pillar":
				if p.charge > 0.0:
					continue
			"fire":
				if p.burns:
					continue
			"plate": # where nobody stands yet; under his own feet it needs no twin
				if p.on or lv.hero.position.distance_to(p.at) < 1.3:
					continue
			"basin", "bed", "root":
				if p.on or p.goes or p.d.get("thirsty", false):
					continue
				if p.kind == "bed":
					here = Geometry3D.get_closest_point_to_segment(Vector3(lv.hero.position.x, p.at.y, lv.hero.position.z), p.at, p.at + Vector3(p.end.x, 0, p.end.z))
			"boat":
				here = p.node.position
				if s.aboard(p, lv.hero.position): # from the deck: the way she sails
					here = lv.hero.position + lv.hero.forward() * 3.0
			"smoke":
				if not p.puffs.any(func(q): return q.back <= 0.0):
					continue
		out.append([here, p.kind])
	return out


## Would light thrown on this mirror go on to a stone or another mirror?
func _leads(s: SlicePieces, m: Dictionary) -> bool:
	var way := Vector3(sin(m.yaw), 0, cos(m.yaw))
	var next := s.mirror_on(m.at + Vector3(0, 1.35, 0), way, 17.0, m.node)
	return not next.is_empty() and s.all("sunstone").any(func(q): return q.gem == next.who and q.lit <= 0.0)
