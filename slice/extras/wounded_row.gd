extends Node3D
## The wounded who walk one behind the other along a broken road (wounded_road.gd). They go by themselves as soon as
## there is ground before their feet and nothing that would hit them, close up when they have to wait, and thank him.
## Nobody falls, nobody dies: where the way ends they stand and say what is missing.

const PACE := 1.3
const WIDE := 1.4 ## between two who walk
const CLOSE := 0.85 ## between two who wait
const PRESSED := 0.7 ## and behind a wall, under arrows: so all eight fit behind one
const TOES := 0.3

var road: SliceExtra
var lv: SliceLevel
var men: Array = [] ## {v, s, y, name, lame, still}
var why := "" ## what the first one waits for: "gap", "ledge", "wall", "arrows", "boulder", "halt"
var _waits := 0.0
var _said := {}
var _quiet := 0.0
var _thanked := 0
var struck := 0 ## how many were knocked down in the raid under way
var _lifting := 0.0
const LIFT := 1.0 ## seconds he holds a hand out to somebody who was knocked down


func gather() -> void:
	var them: Array = road.d.people
	for i in them.size():
		var q: Dictionary = them[i]
		var v := SliceVanara.new()
		v.wakeful = true
		v.set_meta("who", q.who)
		add_child(v)
		v.setup(q.get("look", "runner"), Color.WHITE)
		if q.has("moves"):
			v.take_manner(q.moves)
		v.play_clip("Idle", 0.0)
		var w := SliceWard.new().setup(1.0, 0.45)
		v.add_child(w)
		men.append({"ward": w, "down": false, "v": v, "s": float(road.d.start) - WIDE * i, "y": 0.0, "name": q.get("name", "One of the wounded"), "still": 9.0, "side": 0.12 * (1 if i % 2 else -1), "go": false})
		w.fell.connect(_knocked.bind(men.size() - 1))
	wake_at(float(road.d.start))


# ------------------------------------------------------------------ raids: rakshasas who go for them and not for him
## One of them has been struck: he goes down and cannot go on until Angada helps him up. Nobody dies here.
func _knocked(i: int) -> void:
	var m: Dictionary = men[i]
	if m.down:
		return
	m.down = true
	struck += 1
	m.v.play_action("Hit_Chest", 0.8, 0.05)
	lv.audio.play_at("slam", m.v.position, -6.0, 1.3)
	_quiet = 0.0
	lv.hud.toast("%s is down! Help him up" % m.name if m.name in ["Laghu", "Old vanara"] else "%s is down! Help her up" % m.name if m.name == "Chapala" else "One of the wounded is down! Help them up")


func fallen() -> Array:
	return men.filter(func(m): return m.down)


## Beside one who is down he holds out his hand.
func _hands(dt: float) -> void:
	var near := {}
	var best := 2.1
	for m in fallen():
		var far: float = m.v.position.distance_to(lv.hero.position)
		if far < best:
			best = far
			near = m
	if near.is_empty():
		_lifting = 0.0
		return
	_lifting = _lifting + dt if Input.is_action_pressed("s_interact") else 0.0
	lv.guide.hold("s_interact", "Help %s up" % (near.name if near.name in ["Laghu", "Chapala"] else "them"), clampf(_lifting / LIFT, 0.0, 1.0))
	if _lifting >= LIFT:
		_lifting = 0.0
		near.down = false
		near.ward.mend(1.0)
		near.v.stop_action()
		near.still = 1.0
		_quiet = 0.0
		_say(men.find(near), ["Thank you. I can stand.", "I'm all right. Look behind you!", "Your hand is warm, my prince."][struck % 3])


## Whom this one goes for: somebody who still stands and whom fewest are after, the last ones first.
func to_guard(taken: Array) -> SliceWard:
	for i in range(men.size() - 1, -1, -1):
		if not men[i].down and not men[i].ward in taken:
			return men[i].ward
	return null


func front() -> float:
	return men[0].s if not men.is_empty() else 0.0


func back() -> float:
	return men[-1].s if not men.is_empty() else 0.0


func arrived() -> bool:
	return not men.is_empty() and front() >= float(road.d.goal) - 0.05


## They stand again where they were, on firm ground: the first at s, or behind the gap before it.
func wake_at(s: float) -> void:
	for tries in 60:
		var fine := true
		for i in men.size():
			var q := s - CLOSE * i
			if road.paved(q) == -INF or road.danger(q) != "" or road.walled(q) or absf(road.paved(q) - road.paved(s)) > 0.01:
				fine = false
		if fine:
			break
		s -= 0.5
	for i in men.size():
		men[i].s = s - CLOSE * i
		men[i].y = road.paved(men[i].s)
		_place(men[i], 1.0)


## May somebody at s set his foot at `to`?
func _free(s: float, to: float) -> String:
	var a: float = road.floor_of(s)
	var b: float = road.floor_of(to + TOES)
	if road.walled(to + 0.5):
		return "wall"
	if b == -INF:
		return "gap"
	if absf(b - a) > road.STEP:
		return "ledge"
	var foe: String = road.danger(to + TOES)
	if foe != "" and road.danger(s) == "":
		return foe
	for h in road.d.halts:
		if s <= h.s and to > h.s and not lv.story.holds(h.until):
			return "halt"
	return ""


func _shot_at(s: float) -> bool:
	return road.d.fire.any(func(f): return s > f.from - 1.0 and s < f.to + 1.0)


func tick(dt: float) -> void:
	_quiet -= dt
	_hands(dt)
	var before := front()
	var held := men.any(func(m): return m.down)
	for i in men.size():
		var m: Dictionary = men[i]
		var to: float = m.s + PACE * dt
		var most: float = float(road.d.goal)
		if i > 0:
			var ahead: Dictionary = men[i - 1]
			most = ahead.s - (WIDE if ahead.go and ahead.still <= 0.0 else PRESSED if _shot_at(ahead.s) else CLOSE)
		var what := ""
		if held or m.down:
			most = m.s
		if to > most:
			to = maxf(m.s, minf(to, most))
		if to > m.s:
			what = _free(m.s, to)
		var go: bool = what == "" and to > m.s + 0.0001
		if i == 0:
			why = "down" if held else what
		m.still = 0.0 if go else m.still + dt
		m.go = go
		if go:
			m.s = to
		_place(m, dt)
	_talk(dt, front() > before)
	_make_room()


func _place(m: Dictionary, dt: float) -> void:
	var v: SliceVanara = m.v
	var ground: float = road.floor_of(m.s)
	if ground == -INF: # his stone is still rising, or he stands at the very edge
		ground = m.y
	m.y = ground if dt >= 1.0 else move_toward(m.y, ground, dt * 1.5)
	v.position = road.at(m.s, 0.3 + m.side, m.y)
	v.rotation.y = lerp_angle(v.rotation.y, road.yaw(m.s), 1.0 if dt >= 1.0 else minf(dt * 6.0, 1.0))
	if m.down:
		if v.action == "":
			v.play_clip("Wounded", 0.35)
	elif m.still < 0.12:
		v.play_clip("Walk", 0.25, PACE / 1.4)
	else:
		v.play_clip("Idle", 0.35)


## Is this stone in use by one of them?
func needs(m: Dictionary) -> bool:
	for q in men:
		var p: Vector3 = road.at(q.s)
		var v: Vector2 = m.box.local(p).abs()
		if not m.wall and v.x < m.box.h.x + TOES - 0.02 and v.y < m.box.h.y + TOES - 0.02 and absf(q.y - m.box.y1) < 0.7:
			return true
	for s in road.slabs:
		if m == road.prop(s) and men.any(func(q): return q.s > s.s - TOES and q.s < s.s + s.long + TOES):
			return true
	for c in road.chutes:
		if men.any(func(q): return absf(q.s - c.s) < 1.9) and m == road.shield(c):
			return true
	if m.wall:
		for f in road.d.fire:
			for q in men:
				if q.s > f.from and q.s < f.to and not road.roofed(q.s):
					var p: Vector3 = road.at(q.s, 0.0, q.y + 1.0)
					for a in f.at:
						if m.box.crosses(Vector3(a[0], a[1], a[2]), p):
							return true
	return false


## He walks through nobody: they are pushed aside no farther than the road is wide, he steps round them.
func _make_room() -> void:
	var h := lv.hero
	for m in men:
		var off: Vector3 = (h.position - m.v.position) * Vector3(1, 0, 1)
		if off.length() < 0.62 and absf(h.position.y - m.v.position.y) < 1.2 and h.mover.grounded():
			var way: Vector3 = -road.at(m.s, 1.0) + road.at(m.s) # towards the valley, where there is room
			if off.dot(way) < -0.2:
				way = -way
			var to: Vector3 = h.position + way * minf(0.62 - off.length(), 0.08)
			if lv.world.floor_at(to, 0.6, false).y > h.position.y - 0.7:
				h.mover.pos.x = to.x
				h.mover.pos.z = to.z


const WORDS := {
	"gap": ["The road ends here.", "There is nothing under my feet."],
	"ledge": ["I can't get up there.", "That step is too high for us."],
	"wall": ["They have walled up the road."],
	"arrows": ["They will shoot at us out there.", "We need something to walk behind."],
	"boulder": ["Not while the boulders are coming down."]}


func _say(i: int, what: String) -> void:
	if _quiet > 0.0 or men[i].v.position.distance_to(lv.hero.position) > 40.0:
		return
	_quiet = 5.0
	lv.hud.say(men[i].name, what, 3.5, men[i].v)


## The first says once what is missing; the last says thanks when all have reached a resting place.
func _talk(dt: float, went: bool) -> void:
	_waits = 0.0 if went or arrived() else _waits + dt
	if _waits > 1.2 and WORDS.has(why):
		var key := "%s%d" % [why, int(front() / 6.0)]
		if not _said.has(key):
			_said[key] = true
			_say(0, WORDS[why][_said.size() % WORDS[why].size()])
	while _thanked < road.d.rest.size() and back() > float(road.d.rest[_thanked][0]):
		var r: Array = road.d.rest[_thanked]
		_thanked += 1
		if r.size() > 2 and front() < float(r[0]) + 25.0:
			_quiet = 0.0
			_say(int(r[1]), r[2])
