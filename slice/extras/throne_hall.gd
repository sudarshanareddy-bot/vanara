class_name SliceThroneHall
extends SliceExtra
## Ravana's hall (slice/theatre/ravanas_hall.gd) as a place he walks through: far off in a corner of the land, seen only from inside.
##   "at"      the middle of its floor
##   "moves"   [{"when": facts, "from": "hall" | "city", "at": [x, z] (only from near there), "to": [x, z], "face": degrees, "secs"}]: a short fade, and he is there
##   "garland" the fact from which on he holds Vali's garland; he lays it on the lowest step, and then this extra is done

const WIDE := SliceRavanasHall.WIDE
const DOOR := SliceRavanasHall.DOOR
const BACK := SliceRavanasHall.BACK
const RISE := SliceRavanasHall.RISE
const FRONT := SliceRavanasHall.FRONT

var room: SliceRavanasHall
var env: Environment
var inside := false
var _far := 0.0
var _env0: Environment
var _held: Node3D
var _laid := 0.0
var _going := {}
var _t := 0.0


func first() -> Dictionary:
	return {"moves": [], "garland": "", "at": [0, 0]}


func shape(w: SliceWorld) -> void: # its floor is as flat as a table
	var c := Vector2(d.at[0], d.at[1])
	for z in range(int(c.y + DOOR) - 4, int(c.y + BACK) + 5):
		for x in range(int(c.x - WIDE) - 4, int(c.x + WIDE) + 5):
			var i := (z - w.z0) * (w.wide + 1) + x - w.x0
			if i >= 0 and i < w.heights.size():
				w.heights[i] = 0.0


func keeps_clear(x: float, z: float) -> bool:
	return absf(x - d.at[0]) < WIDE + 5 and z > d.at[1] + DOOR - 5 and z < d.at[1] + BACK + 5


func within(p: Vector3) -> bool:
	return absf(p.x - d.at[0]) < WIDE + 2 and p.z > d.at[1] + DOOR - 2 and p.z < d.at[1] + BACK + 2


func begin() -> void:
	position = Vector3(d.at[0], lv.height_at(d.at[0], d.at[1]), d.at[1])
	room = SliceRavanasHall.new()
	room.lv = lv
	room.level = SliceRavanasHall.Ground.new(lv.world, Vector2(d.at[0], d.at[1]), position.y)
	add_child(room)
	room.build()
	room.court()
	env = room.env
	_shown(false)


func _shown(yes: bool) -> void:
	inside = yes
	room.visible = yes
	var sun := lv.get_node_or_null("Sun")
	if yes:
		_far = lv.cam.far
		_env0 = lv.cam.environment
		lv.cam.far = 90.0
		lv.cam.environment = env
	elif _far > 0.0:
		lv.cam.far = _far
		lv.cam.environment = _env0
	if sun:
		sun.visible = not yes


func _process(_dt: float) -> void: # in the scenes too, when nothing else is asked
	if lv == null or room == null or lv.cam == null:
		return
	if within(lv.hero.position) != inside:
		_shown(not inside)


func tick(dt: float) -> void:
	_travel(dt)
	if d.garland != "" and not on and inside and lv.story.holds([d.garland]):
		_carry(dt)


## He holds it in both hands for as long as he likes. Then there are a few steps to the throne.
func _carry(dt: float) -> void:
	var h := lv.hero
	if _held == null:
		_held = SliceStageThings.make("garland_held")
		add_child(_held)
		h._hands_free(true)
	var low := position + Vector3(0, RISE, FRONT + 0.25)
	if _laid > 0.0:
		_laid += dt
		_held.global_position = _held.global_position.lerp(low + Vector3(0, 0.04, 0), clampf(dt * 5.0, 0, 1))
		SliceLimbs.on(h.skel).bend = 0.7 * sin(minf(_laid / 1.6, 1.0) * PI)
		h.vel = Vector3.ZERO
		if _laid > 1.8:
			SliceLimbs.on(h.skel).rest()
			h.input_enabled = true
			h._hands_free(false)
			finish()
		return
	var f := h.forward()
	var l := SliceLimbs.on(h.skel)
	var at := h.position + f * 0.42 + Vector3(0, 1.12, 0)
	var side := f.cross(Vector3.UP)
	l.aim("hand.L", at - side * 0.2, 1.0)
	l.aim("hand.R", at + side * 0.2, 1.0)
	_held.global_transform = Transform3D(Basis(Vector3.UP, h.facing), at + Vector3(0, 0.05, 0))
	if h.position.distance_to(low) < 2.3:
		lv.tip = "[s_interact]  Lay the garland down"
		if Input.is_action_just_pressed("s_interact") and h.input_enabled:
			_laid = 0.01
			h.input_enabled = false
			h.facing = atan2(low.x - h.position.x, low.z - h.position.z)
			lv.audio.tone("bell", -14.0, 0.6)


## A door that takes him closer to this place than his feet would: the sign leads there. INF: none.
func door_to(goal: Vector3) -> Vector3:
	var he := lv.hero.position
	for q: Dictionary in d.moves:
		if q.has("at") and (q.from == "hall") == inside and lv.story.holds(q.when):
			var door := lv.ground(q.at)
			if door.distance_to(he) + lv.ground(q.to).distance_to(goal) < he.distance_to(goal):
				return door
	return Vector3.INF


func _travel(dt: float) -> void:
	if _going.is_empty():
		for q: Dictionary in d.moves:
			var near: bool = not q.has("at") or Vector2(q.at[0], q.at[1]).distance_to(Vector2(lv.hero.position.x, lv.hero.position.z)) < 6.0
			if (q.from == "hall") == inside and near and lv.story.holds(q.when) and lv.played == null or q == _going:
				_t += dt
				if _t > float(q.get("secs", 0.3)):
					_going = q
					_t = 0.0
					lv.hud.fade_to(1.0, 0.35)
				return
		_t = 0.0
		return
	_t += dt
	if _t > 0.45:
		var to: Array = _going.to
		var high: float = to[2] if to.size() > 2 else 0.0
		lv.stand_at(Vector3(to[0], 0, to[1]))
		if high > 0.0:
			lv.hero.position = Vector3(to[0], high, to[1])
			lv.hero.mover.place(lv.hero.position)
			lv.checkpoint = lv.hero.position
		lv.hero.facing = deg_to_rad(float(_going.get("face", 0.0)))
		_shown(within(lv.hero.position))
		lv.snap_camera()
		_going = {}
		_t = 0.0
		lv.hud.fade_to(0.0, 0.6)
		lv.progress.want()


## Tells the robot how its part is done.
func robot(w: Object, m: SliceTask) -> bool:
	if m.d.type != "solve" or not m.id in d.get("opens", []):
		return false
	await w._go(position + Vector3(0, 0, FRONT - 1.2), 0.6)
	for i in 30:
		if on:
			break
		await w._press("s_interact")
		await w.t._frames(12)
	return true
