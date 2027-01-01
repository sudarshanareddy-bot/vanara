class_name SliceParry
extends RefCounted
## Angada's parry: the glint that warns, the moment that counts, the clash, and what it opens.
## Held, the button blocks. How easy it is: difficulty.gd. Tune the feel in the numbers below. A level may listen to `met`; who strikes at him asks meets().

signal met(foe: SliceDemon, clean: bool) ## he has turned a blow aside

const EARLY := 0.08 ## the weapon flashes this long after a press would first count: a press a little before the flash is good too
const EASE := 0.12 ## so much earlier a press still turns aside the blow of an ordinary one, who gives no warning
const REACH := 1.3 ## metres from him at which an arrow or a stone is struck back
const BEAT := 0.12 ## he throws the weapon aside before his answer begins
const COUNTER := 1.5 ## seconds in which his answer bites
const BITE := 1.7 ## how much harder the answer hits
const STRIDE := 2.6 ## metres further he steps to the next one, once the last is out of the fight

var h: SliceHero
var t := -1.0 ## since the press; below 0: he is not parrying
var counter := 0.0
var clean := false ## how the last one was
var _beat := 0.0
var count := 0 ## parries in this level
var _hit := {} ## the blow that has just struck him: a press right after it still counts
var _next := "" ## a blow asked for while he waits for the clash
var _empty := 0.0 ## his last press met nothing: for so long the next one only blocks
var _dull := false ## this press is such a one
var _in_combo := -1 ## where his combo was: it goes on after the parry


func _init(hero: SliceHero) -> void:
	h = hero


func tick(dt: float) -> void:
	counter = maxf(0.0, counter - dt)
	_empty = maxf(0.0, _empty - dt)
	if not _hit.is_empty():
		_hit.t += dt
	if _beat > 0.0:
		_beat -= dt
		if _beat <= 0.0 and _next != "":
			_go_on()
		return
	if t < 0.0:
		return
	var room := SliceDifficulty.of("parry") + EASE * int(SliceRanks.two_kinds)
	if t <= room and t + dt > room:
		_empty = SliceDifficulty.of("empty")
	t += dt
	var up := Input.is_action_pressed("s_parry") and h.input_enabled
	if _next != "" and (t > room or t > 0.15 and not up and _threat() == null):
		return _go_on() # nothing comes: his blow is not held back
	if t < room or up:
		if h.action == "Gada_Guard" and h.anim.current_animation_position > 0.28: # he stands behind his weapon
			h.anim.speed_scale = 0.0
			h.action_left = 1.0
	else:
		_leave()


func waiting() -> bool:
	return t >= 0.0 or _beat > 0.0


func press() -> void:
	if not h.me.fights or t >= 0.0 or h.dead or not h.mover.grounded() or h.dodge_t > 0.0 or h.land_lock > 0.0 or not (h.finishing.is_empty() or h.finished()) or h.level.loose.held:
		return
	_in_combo = (SliceMoves.KIT[h.weapon].light as Array).find(h.move_id)
	h._end_attack()
	h.crouch(false)
	t = 0.0
	_dull = _empty > 0.0
	if _dull:
		_empty = SliceDifficulty.of("empty")
	_beat = 0.0
	_next = ""
	if not _dull and not _hit.is_empty() and _hit.t <= SliceDifficulty.of("late") and is_instance_valid(_hit.foe) and not _hit.foe.dead:
		h.hp = minf(h.max_hp, h.hp + _hit.lost) # a breath too late is still in time
		meets(_hit.foe)
		return
	var d := _threat()
	if d:
		_face(d)
	h.play_action("Gada_Guard", 1.0, 0.04)
	h.level.audio.play_at("swing0", h.global_position, -9.0, 1.5)


## Asked for a blow while he waits: it comes right after the clash. True: it is kept.
func keeps(heavy: bool) -> bool:
	if not waiting():
		return false
	_next = "heavy" if heavy else "light"
	return true


## This one's blow has struck him.
func struck_by(d: SliceDemon, lost: float) -> void:
	_hit = {"foe": d, "lost": lost, "t": 0.0}


## Struck, thrown or gone: no more of it.
func drop() -> void:
	if t >= 0.0:
		h.anim.speed_scale = 1.0
	t = -1.0
	_beat = 0.0
	_next = ""


## This press still turns aside what lands now.
func turns(d: SliceDemon = null) -> bool:
	return t >= 0.0 and t <= SliceDifficulty.of("parry") + (EASE if d and not d.grave else 0.0) and not _dull


## A rakshasa's blow lands now. True: it is turned aside, and he is open.
func meets(d: SliceDemon) -> bool:
	if not turns(d):
		return false
	_empty = 0.0
	_hit = {}
	clean = t <= SliceDifficulty.of("clean")
	count += 1
	_face(d)
	counter = COUNTER
	h.invuln = maxf(h.invuln, 0.4)
	h.bhakti = minf(h.max_bhakti, h.bhakti + (8.0 if clean else 4.0))
	h.play_action("Gada_Parry", 1.0, 0.0)
	_clash(d)
	d.turned_aside(clean, h.global_position)
	met.emit(d, clean)
	t = -1.0
	_beat = BEAT
	return true


## The light blow after a parry carries his combo on; the heavy one lifts them off their feet.
func answer(heavy: bool) -> String:
	if counter <= 0.0:
		return ""
	var kit: Dictionary = SliceMoves.KIT[h.weapon]
	if heavy:
		return kit.after[mini(1, kit.after.size() - 1)]
	return kit.light[mini(maxi(_in_combo + 1, 1), kit.light.size() - 1)]


## How much harder this blow is because of the parry before it. Used up by asking.
func bite() -> float:
	if counter <= 0.0:
		return 1.0
	counter = 0.0
	return BITE


## An arrow or a stone is at him. True: he strikes it back, to `bolt.dir`.
func returns(bolt: Dictionary) -> bool:
	if not turns() or bolt.fx != "dust":
		return false
	_empty = 0.0
	var at: Vector3 = bolt.node.global_position
	var back := -(bolt.dir as Vector3)
	var best := 40.0
	for d in h.level.demons: # whoever stands there, best of all the one who shot
		if not is_instance_valid(d) or d.dead or not d.visible or d.look.has("friend"):
			continue
		var to: Vector3 = d.global_position + Vector3(0, d.tall() * 0.55, 0) - at
		var off := rad_to_deg((-(bolt.dir as Vector3)).angle_to(to))
		if off < best:
			best = off
			back = to.normalized()
	bolt.dir = back
	bolt.speed *= 1.35
	bolt.drop = 0.0
	bolt.life = 2.0
	bolt.back = true
	bolt.node.look_at(at + back, Vector3.UP if absf(back.y) < 0.95 else Vector3.RIGHT, true)
	h.aim = (back * Vector3(1, 0, 1)).normalized()
	h.facing = atan2(h.aim.x, h.aim.z)
	h.anim.speed_scale = 1.0
	h.play_action("Gada_Parry", 1.2, 0.0)
	count += 1
	counter = COUNTER
	t = -1.0
	_beat = BEAT
	SliceBits.of(h.level).star(at, 0.5, Color(2.8, 1.5, 0.35), 0.07)
	SliceFx.burst(h.level, at, "sparks", back, 1.2)
	h.level.hitstop(0.07)
	h.level.audio.play_at("hit0", at, 0.0, 2.1)
	_feel()
	return true


## An arrow or a stone on its way to him flashes, like a weapon, as long before it arrives.
func warns(bolt: Dictionary) -> void:
	if bolt.fx != "dust" or bolt.has("back") or bolt.has("flashed") or not bolt.get("grave", true) or h.dead:
		return
	var at: Vector3 = bolt.node.global_position
	var to := h.global_position + Vector3(0, 1.0, 0) - at
	if to.dot(bolt.dir) <= 0.0 or to.slide(bolt.dir.normalized()).length() > 1.3 or to.length() - REACH > lead() * bolt.speed:
		return
	bolt.flashed = true
	SliceBits.of(h.level).star(at + (h.level.cam.global_position - at).normalized() * 0.4, 0.95, Color(3.2, 3.0, 2.4), 0.26)


func _feel() -> void:
	var keys := SliceKeys.new()
	if keys.has_method("feel"): # from the controller's branch
		keys.call("feel", "parry")


## His weapon is up: what is left of a blow that was not parried.
func softens() -> float:
	return SliceDifficulty.of("block") if t >= 0.0 else 1.0


## A blow stopped, not turned aside: he keeps his guard and slides back a little.
func blocks(from: Vector3) -> void:
	var to := ((from - h.global_position) * Vector3(1, 0, 1)).normalized()
	h.mover.shove(-to * 0.35)
	SliceFx.burst(h.level, h.global_position + to * 0.6 + Vector3(0, 1.3, 0), "sparks", Vector3.UP, 0.9)
	h.level.hitstop(0.05)
	h.level.audio.play_at("hit0", h.global_position, -4.0, 1.4)


## How much further than usual he goes for the next one.
func stride(was: Variant) -> float:
	if counter > 0.0 or is_instance_valid(was) and (was.dead or was.state in ["launched", "down", "pinned"]):
		return STRIDE
	return 0.0


func _go_on() -> void:
	h.anim.speed_scale = 1.0
	if t >= 0.0: # cut short before anything came
		_empty = SliceDifficulty.of("empty")
	var heavy := _next == "heavy"
	_next = ""
	t = -1.0
	h.stop_action()
	h.start_attack(heavy)


func _leave() -> void:
	h.anim.speed_scale = 1.0
	t = -1.0
	h.stop_action()


## Whose blow is on its way, nearest to landing.
func _threat() -> SliceDemon:
	var best: SliceDemon = null
	var least := INF
	for d in h.level.demons:
		if not is_instance_valid(d) or d.dead or d.state != "windup" or d.position.distance_to(h.position) - d.radius > 5.0:
			continue
		var left: float = d._windup() - d.st_t
		if left < least:
			least = left
			best = d
	return best


func _face(d: SliceDemon) -> void:
	var to := (d.global_position - h.global_position) * Vector3(1, 0, 1)
	if to.length() > 0.1:
		h.aim = to.normalized()
		h.facing = atan2(h.aim.x, h.aim.z)


## Sparks where the weapons meet, and the world holds its breath.
func _clash(d: SliceDemon) -> void:
	var lv: SliceLevel = h.level
	var to := (d.global_position - h.global_position) * Vector3(1, 0, 1)
	var at := h.global_position + to.normalized() * minf(to.length() * 0.5, 0.9) + Vector3(0, 1.35, 0)
	var near := at + (lv.cam.global_position - at).normalized() * 0.5
	var side := to.normalized().cross(Vector3.UP)
	var b := SliceBits.of(lv)
	var big := clampf(d.tall() / 1.9, 1.0, 1.7) # a great blow stopped throws more
	b.star(near, (0.75 if clean else 0.5) * big, Color(2.8, 1.5, 0.35), 0.07) # gold, small and gone at once: the clash itself must be seen
	for s in [-1.0, 1.0]: # sparks spray to both sides, as off a grindstone
		b.throw("glow", int((34 if clean else 18) * big), at, {"dir": (side * s + Vector3.UP * 0.55).normalized(), "spread": 34.0, "speed": [3.5 * big, (13.0 if clean else 9.0) * big], "fall": 15.0, "drag": 2.2,
			"life": [0.25, 0.65], "size": [0.05 * big, 0.1 * big], "long": 1.5, "colours": [Color(3.0, 1.7, 0.45), Color(2.6, 0.95, 0.15), Color(3.2, 2.6, 1.4)]})
	SliceFx.burst(lv, h.global_position + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.7)
	if not d.grave: # one of the many: struck aside in passing, the world does not stop for him
		lv.hitstop(0.07)
		lv.audio.play_at("hit0", at, 0.0, 1.9)
		_feel()
		return
	lv.hitstop(0.15 if clean else 0.09)
	lv.slow_motion(0.42 if clean else 0.2, 0.35 if clean else 0.55)
	if lv.shake_enabled and not SliceViews.calm: # no lv.kick(): that shakes the pad as well, and the parry has a feel of its own
		lv._kick += Vector3(randf_range(-1, 1), randf_range(-0.5, 0.5), randf_range(-1, 1)).normalized() * (0.34 if clean else 0.2)
	_feel()
	if clean:
		lv.close_up(0.55) # the eye leans in
	lv.audio.play_at("hit0", at, 2.0, 1.9) # stands in until there is a sound of its own
	lv.audio.play("bell", -8.0 if clean else -14.0)


## How long before a blow the weapon flashes.
static func lead() -> float:
	return SliceDifficulty.of("parry") - EARLY


## The flash on a weapon that says: this one can be parried, now.
static func glint(d: SliceDemon) -> void:
	var w: Node3D = d.arms.get("R")
	var at := d.global_position + Vector3(0, d.tall() * 0.8, 0)
	if is_instance_valid(w):
		var far := 0.6
		for m in w.find_children("*", "MeshInstance3D", true, false) + ([w] if w is MeshInstance3D else []):
			far = maxf(far, (w.global_transform.affine_inverse() * m.global_transform * m.get_aabb() as AABB).end.y)
		at = w.global_transform * Vector3(0, far * 0.85, 0)
	at += (d.level.cam.global_position - at).normalized() * 0.4
	SliceBits.of(d.level).star(at, 0.95, Color(3.2, 3.0, 2.4), 0.26)
