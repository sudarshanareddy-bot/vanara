class_name SliceBay
extends RefCounted
## The Ocean's power over a whole bay (puzzle pieces "bay" and "beast"; pieces.gd keeps them).
## Pressed once, the sea draws back and stands as a wall at the mouth of the bay, for `secs`. Pressed again, or when the
## time is over, it comes in as one great wave: it takes rakshasas, throws Angada over unless he stands high, and
## carries off every beast whose rings are all broken.
##   bay: at = the middle of its shore, yaw = the way the wave runs (from the sea to the land), far = metres from its
##        mouth to the shore, wide, low = how deep the water sinks, secs. It is "on" once the sea has ever drawn back.
##   beast: size, rings (each breaks after `blows` hits, and stays broken), reached only while the sea is out.
##        It is "on" when a wave has set it free.

const GOES := 2.4 ## seconds in which the sea draws back
const RUNS := 13.0 ## metres a second the wave runs
const SAFE := 1.0 ## who stands less than this below the high water is not swept away

var all: SlicePieces
var lv: SliceLevel
var out := {} ## the bay whose water is gone
var t := 0.0
var coming := false
var at := 0.0 ## how far the wave has run
var _wall: MeshInstance3D
var _hit := {}
var _wash := 0.0
var _told := false
var _high := 0.0


func _init(pieces: SlicePieces) -> void:
	all = pieces
	lv = pieces.lv


static func way(p: Dictionary) -> Vector3:
	return Vector3(sin(p.yaw), 0, cos(p.yaw))


## Where a place lies in the bay: x to its side, y metres from its mouth.
static func lies(p: Dictionary, q: Vector3) -> Vector2:
	var to: Vector3 = q - p.at
	return Vector2(to.dot(way(p).cross(Vector3.UP)), to.dot(way(p)) + float(p.d.far))


static func inside(p: Dictionary, q: Vector3, more := 0.0) -> bool:
	var on := lies(p, q)
	return absf(on.x) < p.d.wide * 0.5 + more and on.y > -more and on.y < p.d.far + 9.0 + more


## The bay whose water would listen to him here.
func here(q: Vector3) -> Dictionary:
	if not out.is_empty():
		return out
	for p in all.all("bay"):
		if inside(p, q, 3.0):
			return p
	return {}


## He holds up his hand: the sea goes, or comes.
func call_(p: Dictionary) -> void:
	if not out.is_empty():
		if not coming and t > GOES:
			_come()
		return
	out = p
	p.on = true
	t = 0.0
	at = 0.0
	coming = false
	_told = false
	_hit = {}
	_high = SliceCountry.WATER
	_wall = SliceGlory.roller(lv, p.d.wide * 1.25)
	_wall.rotation.y = p.yaw
	_wall.scale = Vector3(1, 1.7, 1.2)
	lv.audio.play_at("swing2", p.at, 3.0, 0.3)
	lv.audio.play_at("slam", p.at, -2.0, 0.4)
	lv.kick(0.25)


func _come() -> void:
	coming = true
	t = 0.0
	lv.audio.play_at("slam", _wall.position, 4.0, 0.4)
	lv.kick(0.3)


func _water(y: float) -> void:
	SliceCountry.WATER = y
	if lv.sea:
		lv.sea.position.y = y


func left() -> float:
	return maxf(0.0, out.d.secs - t) if not out.is_empty() and not coming else 0.0


func tick(dt: float) -> void:
	if out.is_empty():
		var p := here(lv.hero.position)
		if not p.is_empty() and lv.gifts.now() == "ocean" and lv.gifts.ready_share() >= 1.0 and not (p.on and _all_free(p)):
			lv.tip = "[s_gift]  Ask the sea to draw back"
		return
	t += dt
	var p := out
	var go := way(p)
	var low: float = p.d.low
	if not coming:
		var k := smoothstep(0.0, GOES, t)
		_water(lerpf(_high, low, k))
		_stand(p, 0.0, clampf(k * 1.3, 0.05, 1.0))
		for q in all.all("beast"):
			_strain(q)
		if t > GOES:
			lv.tip = "[s_gift]  Call the wave    %d" % ceili(left()) if lv.tip == "" or lv.tip.begins_with("[s_gift]") else lv.tip
		if left() < 5.0 and not _told:
			_told = true
			lv.hud.toast("The sea is coming back. Get up on high ground")
			lv.audio.play_at("growl0", _wall.position, 2.0, 0.35)
		if left() < 5.0:
			lv.kick(0.05)
		if t >= p.d.secs:
			_come()
		return
	at += RUNS * dt
	var ends: float = p.d.far + 4.0
	_water(lerpf(low, _high, smoothstep(ends * 0.25, ends, at)))
	var shown := minf(at, ends)
	_stand(p, shown, 1.0 if at < ends else 1.0 - (at - ends) * 0.12)
	_wash -= dt
	if _wash <= 0.0 and at < ends:
		_wash = 0.05
		lv.kick(0.1)
		var side := go.cross(Vector3.UP)
		for i in 5:
			var q: Vector3 = _wall.position + side * randf_range(-0.5, 0.5) * p.d.wide + Vector3(0, 3.4, 0)
			SliceBits.of(lv).throw("drop", 8, q, {"dir": go + Vector3.UP, "spread": 34.0, "speed": [2.5, 7.5], "round": 0.9, "fall": 13.0, "life": [0.5, 1.1], "size": [0.06, 0.18], "long": 0.8, "colours": [Color(0.86, 0.95, 0.95), Color(0.60, 0.82, 0.84)]})
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and not d.dead and not _hit.has(d) and inside(p, d.position, 4.0) and lies(p, d.position).y < at and d.position.y < _high - SAFE:
			_hit[d] = true
			if not d is SliceBoss:
				d._drown()
	var h := lv.hero
	if not _hit.has(h) and inside(p, h.position, 4.0) and lies(p, h.position).y < at:
		_hit[h] = true
		if h.position.y < _high - SAFE and h.mover.state != "swim":
			h.take_hit(14.0, h.position - go)
			h.mover.shove(go * 1.5)
			SliceFx.splash(lv, h.position + Vector3(0, 1, 0), 2.4)
			lv.hud.toast("The wave takes you. Stand high when it comes")
	for q in all.all("beast"):
		if not q.on and q.broken >= q.rings.size() and inside(p, q.at) and lies(p, q.at).y < at:
			_free(q, -go)
	if at > ends + 9.0:
		_water(_high)
		_wall.queue_free()
		out = {}


func _all_free(p: Dictionary) -> bool:
	var mine := all.all("beast").filter(func(q): return inside(p, q.at))
	return not mine.is_empty() and mine.all(func(q): return q.on)


## The wave, so far from the mouth of the bay and so high (0 to 1).
func _stand(p: Dictionary, far: float, much: float) -> void:
	var q: Vector3 = p.at + way(p) * (far - float(p.d.far))
	_wall.position = Vector3(q.x, maxf(SliceCountry.WATER, lv.height_at(q.x, q.z)) - 0.2, q.z)
	SliceGodFx.sea_level(_wall, much, lv.elapsed)


# ------------------------------------------------------------------ the beasts
## Where its rings are let into the sea floor: left and right of it, in pairs from its shoulders to its tail.
static func ring_at(p: Dictionary, i: int) -> Vector3:
	var s: float = p.d.size
	var pairs := ceili(p.d.rings / 2.0)
	var row := i / 2
	var z := lerpf(1.9, -2.6, float(row) / maxf(pairs - 1, 1)) if pairs > 1 else (1.5 if i == 0 else -1.7)
	return Vector3((1.0 if i % 2 == 0 else -1.0) * (1.55 * s + 1.5), 0, z * s)


static func make(all_: SlicePieces, p: Dictionary, n: Node3D) -> void:
	var s: float = p.d.size
	var fish := SliceCaptive.new(all_.lv, s)
	fish.position = Vector3(0, 0.78 * s, 0)
	n.add_child(fish)
	fish.set_process(not all_.ghost)
	p.merge({"fish": fish, "rings": [], "broken": 0, "says": 0.0})
	var iron := all_._solid(Color(0.13, 0.11, 0.10), 0.8, 0.45)
	var link := TorusMesh.new()
	link.inner_radius = 0.13
	link.outer_radius = 0.23
	link.rings = 10
	link.ring_segments = 6
	var big := TorusMesh.new()
	big.inner_radius = 0.34
	big.outer_radius = 0.52
	big.rings = 14
	big.ring_segments = 8
	for i in int(p.d.rings):
		var foot := ring_at(p, i)
		var hub := Node3D.new()
		n.add_child(hub)
		hub.position = foot
		if not all_.ghost:
			var w := foot.rotated(Vector3.UP, p.yaw) + p.at as Vector3
			hub.position.y = all_.lv.height_at(w.x, w.z) - p.at.y
		all_._part(hub, all_._box(1.1, 0.7, 1.1), all_._solid(SlicePieces.ROCK.darkened(0.25)), Vector3(0, 0.2, 0))
		var hot := all_._solid(Color(0.75, 0.24, 0.06), 0.5, 0.5, 0.7)
		var ring := all_._part(hub, big, hot, Vector3(0, 0.95, 0), Vector3(PI / 2, 0, 0))
		var chain := Node3D.new() # from the ring up over its back
		hub.add_child(chain)
		var from := Vector3(0, 1.1, 0)
		var to := Vector3(-foot.x, 1.75 * s - hub.position.y, 0)
		var many := int(from.distance_to(to) / 0.36) + 1
		for j in many + 1:
			var k := float(j) / many
			var m := all_._part(chain, link, iron, from.lerp(to, k) + Vector3(0, sin(k * PI) * 0.35 * s, 0))
			m.rotation = Vector3(PI / 2 if j % 2 else 0.0, 0, atan2(to.y - from.y, to.x - from.x))
		p.rings.append({"hub": hub, "ring": ring, "chain": chain, "hits": 0, "off": false, "hot": hot})
	if not all_.ghost:
		p.box = all_._solid_box(p, Vector2(1.15 * s, 3.4 * s), -1.0, 1.6 * s)


## What he sees and is told near it while the sea is out.
func _strain(p: Dictionary) -> void:
	if p.on:
		return
	for r in p.rings:
		if not r.off:
			r.hot.emission_energy_multiplier = 0.9 + 0.5 * sin(lv.elapsed * 4.0)
			if r.hub.global_position.distance_to(lv.hero.position) < 3.2:
				lv.tip = "[s_attack]  Strike the ring"


## A blow of his: does it meet a ring?
func struck(h: SliceHero, c: Dictionary) -> void:
	for p in all.all("beast"):
		if p.on or h.position.distance_to(p.at) > 9.0 * p.d.size + 4.0:
			continue
		for r in p.rings:
			var spot: Vector3 = r.hub.global_position
			var to := (spot - h.position) * Vector3(1, 0, 1)
			if r.off or to.length() > float(c.get("range", 2.0)) + 0.9 or absf(spot.y - h.position.y) > 2.0 or to.length() > 1.2 and h.forward().angle_to(to) > 1.2:
				continue
			if spot.y < SliceCountry.WATER - 0.9: # too deep to be reached
				continue
			r.hits += 2 if c.dmg >= 22.0 else 1
			lv.spark(spot + Vector3(0, 0.95, 0), 1.3)
			lv.audio.play_at("hit0", spot, 0.0, 0.5)
			lv.hitstop(0.06)
			if r.hits >= int(p.d.blows):
				_snap(p, r)


func _snap(p: Dictionary, r: Dictionary) -> void:
	r.off = true
	p.broken += 1
	r.ring.hide()
	r.chain.hide()
	var spot: Vector3 = r.hub.global_position + Vector3(0, 1.0, 0)
	lv.ground_impact(r.hub.global_position, 0.8)
	SliceBits.of(lv).throw("shard", 34, spot, {"spread": 75.0, "speed": [2.0, 6.5], "round": 0.5, "fall": 14.0, "life": [0.6, 1.2], "size": [0.08, 0.24], "spin": 2.0, "floor": spot.y - 0.9, "colours": [Color(0.2, 0.17, 0.15), Color(0.8, 0.3, 0.08)]})
	lv.audio.play_at("slam", spot, 1.0, 0.8)
	var more: int = p.rings.size() - p.broken
	lv.hud.toast("The last ring breaks. Now it needs the wave" if more == 0 else "One ring more" if more == 1 else "%d rings more" % more)


func _free(p: Dictionary, sea: Vector3) -> void:
	p.on = true
	lv.world.boxes.erase(p.box)
	var fish: SliceCaptive = p.fish
	fish.reparent(all)
	fish.go(sea)
	SliceFx.splash(lv, Vector3(p.at.x, SliceCountry.WATER, p.at.z), 3.0 * p.d.size)
	lv.audio.play_at("ward", p.at, 3.0, 0.5)
