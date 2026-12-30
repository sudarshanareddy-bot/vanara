class_name SliceEntrance
extends RefCounted
## How a boss comes on: a short film of his own, played on the spot. Which one:
## slice/boss/entrances.json, by the name of the boss's file.
##   secs     how long it lasts; title: when his name appears (seconds)
##   way      "walk": from [side, up, front] to his place, between the seconds of "over", with "clip" at "pace"
##            "rise": out of the ground or the water, that many metres in "over"
##            "stone": he stands like a statue until "wakes"
##            "blink": [[second, side, front], ...] now here, now there, last of all in his place
##   steps    [first second, seconds between, strength]: his feet shake the ground on the way
##   acts     [[second, clip, speed], ...]
##   fx       [[second, kind, [side, up, front], strength], ...] kinds of fx.gd, "impact" for a blow on the ground, "bolt" for lightning
##   kick     [[second, strength], ...]; sound [[second, name, loudness, pitch], ...]
##   cam      [{secs, eye, to, at, till, fov, zoom, on}, ...] eye moves to "to", looks from "at" to "till"
## Places are [side, up, front] in metres from where he will stand; "front" is
## towards Angada. "on": "him" counts from where he is now, "angada" from behind Angada's shoulder.

var arena: SliceArena
var d := {}
var home := Vector3.ZERO
var ahead := Vector3.BACK
var _was := -1.0
var _named := false
var lift := 0.0 ## how far over (or under) the ground his body is


static func of(file: String) -> Dictionary:
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://slice/boss/entrances.json"))
	return all.get(file, {})


func begin(a: SliceArena, b: SliceDemon, what: Dictionary) -> void:
	arena = a
	d = what
	home = b.position
	var to: Vector3 = (a.level.hero.position - home) * Vector3(1, 0, 1)
	ahead = to.normalized() if to.length() > 0.5 else Vector3.BACK
	a.level.hero.facing = atan2(-ahead.x, -ahead.z)


func at(p: Array, from := home) -> Vector3:
	var side := ahead.cross(Vector3.UP)
	var q := from + side * float(p[0]) + ahead * float(p[2])
	q.y = from.y + float(p[1])
	return q


func _due(t: float, sec: float) -> bool:
	return _was < sec and t >= sec


## The boss's own part, once a frame.
func act(b: SliceBoss, dt: float) -> void:
	var t: float = arena.intro_t
	var lv: SliceLevel = arena.level
	b.facing = atan2(ahead.x, ahead.z)
	b.visible = true
	var over: Array = d.get("over", [0.0, 1.0])
	var k := clampf((t - over[0]) / maxf(over[1] - over[0], 0.01), 0.0, 1.0)
	var moving := false
	match d.get("way", ""):
		"walk":
			var p := at(d.from).lerp(home, k)
			p.y = lv.height_at(p.x, p.z)
			lift = float(d.from[1]) * (1.0 - k * k)
			b.position = p
			moving = k > 0.0 and k < 1.0
			var beat: Array = d.get("steps", [])
			if moving and not beat.is_empty() and t >= beat[0] and floorf((t - beat[0]) / beat[1]) != floorf((_was - beat[0]) / beat[1]):
				var foot := p + ahead * b.tall() * 0.12
				lv.ground_impact(foot, 0.9 * beat[2])
				lv.kick(0.35 * beat[2])
		"rise":
			b.position = home
			lift = -float(d.deep) * (1.0 - k * k * (3.0 - 2.0 * k))
		"stone":
			b.position = home
		"blink":
			for q in d.places:
				if _due(t, q[0]):
					SliceFx.burst(lv, b.position + Vector3(0, 0.2, 0), d.puff, Vector3.UP, 2.0)
					b.position = at([q[1], 0, q[2]])
					b.position.y = lv.height_at(b.position.x, b.position.z)
					SliceFx.burst(lv, b.position + Vector3(0, b.tall() * 0.5, 0), "ash", Vector3.UP, 1.6)
					lv.audio.play_at("swing2", b.position, -4.0, 0.8)
	b.visible = t >= d.get("seen", 0.0)
	if b is SliceGiant and b.beast:
		b.beast.position.y = lift
	if d.get("way", "") == "stone" and t < d.wakes:
		b.play_clip("idle", 0.0)
		b.anim.speed_scale = 0.0
	elif b.action == "":
		b.play_clip(d.get("clip", "walk") if moving else "idle", 0.25, d.get("pace", 1.0) if moving else 1.0)
	for q in d.get("acts", []):
		if _due(t, q[0]):
			b.anim.speed_scale = 1.0
			b.play_action(q[1], q[2], 0.18)
	for q in d.get("fx", []):
		if _due(t, q[0]):
			var p := at(q[2])
			match q[1]:
				"impact":
					p.y = lv.height_at(p.x, p.z)
					lv.ground_impact(p, q[3])
					lv.loose.blast(p, 2.0 + 1.5 * q[3], 5.0) if lv.loose else null
				"splash":
					SliceFx.splash(lv, p, q[3])
				_:
					SliceFx.burst(lv, p, q[1], Vector3.UP, q[3])
	for q in d.get("kick", []):
		if _due(t, q[0]):
			lv.kick(q[1])
	for q in d.get("sound", []):
		if _due(t, q[0]):
			lv.audio.play_at(q[1], b.position, q[2], q[3])
	if not _named and t >= d.get("title", 0.5):
		_named = true
		name_him(b)
	_was = t


func name_him(b: SliceBoss) -> void:
	_named = true
	var left: float = maxf(arena.intro_len - arena.intro_t - 0.6, 2.4)
	arena.level.hud.story("", b.plan.name.get_slice(",", 0).to_upper(), b.plan.intro, left, true)


## He stands where the fight begins, however soon the film was cut short.
func end(b: SliceDemon) -> void:
	b.position = home
	lift = 0.0
	b.visible = true
	b.anim.speed_scale = 1.0
	if b is SliceGiant and b.beast:
		b.beast.position.y = 0.0
	if not _named:
		name_him(b as SliceBoss)


var _shot := -1
var _flip := 1.0


func _turned(p: Array) -> Array:
	return [p[0] * _flip, p[1], p[2]]


## Does stone stand between the lens and him, now or at the end of this shot?
func _hidden(s: Dictionary, from: Vector3) -> bool:
	var last: Vector3 = home if s.get("on", "") == "him" else from
	var ends := [[at(_turned(s.eye), from), at(s.at, from)], [at(_turned(s.get("to", s.eye)), last), at(s.get("till", s.at), last)]]
	ends.append([ends[0][0].lerp(ends[1][0], 0.5), ends[0][1].lerp(ends[1][1], 0.5)])
	for q in ends:
		for k in 10:
			var p: Vector3 = q[0].lerp(q[1], k * 0.09)
			for o in [Vector3.ZERO, Vector3(0.5, 0, 0), Vector3(-0.5, 0, 0), Vector3(0, 0, 0.5), Vector3(0, 0, -0.5)] if k == 0 else [Vector3.ZERO]:
				if arena.level.world.in_stone(p + o):
					return true
	return false


func film(cam: Camera3D, t: float) -> void:
	var back := cam.global_transform
	var shots: Array = d.cam
	var i := 0
	var into := t
	while i < shots.size() - 1 and into > shots[i].secs:
		into -= shots[i].secs
		i += 1
	var s: Dictionary = shots[i]
	var k := smoothstep(0.0, 1.0, clampf(into / s.secs, 0.0, 1.0))
	var on: String = s.get("on", "")
	var from := home
	if on == "him":
		from = arena._intro_for.position
	elif on == "angada":
		from = arena.level.hero.position
	if i != _shot: # where a pillar would stand before the lens, he films from the other side
		_shot = i
		_flip = 1.0
		if on == "angada": # past his shoulder to the other one: from the side where no pillar hides him
			var him := home + Vector3(0, 2.0, 0)
			if not arena.level.world.sees(at(_turned(s.get("to", s.eye)), from), him):
				_flip = -1.0
				if not arena.level.world.sees(at(_turned(s.get("to", s.eye)), from), him):
					_flip = 1.0
		elif _hidden(s, from):
			_flip = -1.0
			if _hidden(s, from):
				_flip = 1.0
	var eye := at(_turned(s.eye), from).lerp(at(_turned(s.get("to", s.eye)), from), k)
	eye.y = maxf(eye.y, arena.level.height_at(eye.x, eye.z) + 0.25)
	var look_from := home if on == "angada" else from
	var look := at(s.at, look_from).lerp(at(s.get("till", s.at), look_from), k)
	var view := Transform3D(Basis(), eye).looking_at(look)
	var blend := smoothstep(arena.intro_len - (1.6 if SliceViews.calm else 0.75), arena.intro_len, t)
	cam.global_transform = view.interpolate_with(back, blend)
	cam.fov = lerpf(lerpf(s.get("fov", 46.0), s.get("zoom", s.get("fov", 46.0)), k), 40.0, blend)
