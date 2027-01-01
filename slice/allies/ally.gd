class_name SliceAlly
extends SliceVanara
## A companion of Angada: walks with him, bounds through the trees when he
## climbs or runs ahead, keeps low when he does, fights beside him, and kneels
## when hurt too badly instead of dying. Who there is stands in KINDS, one entry
## each; who comes along in a level stands in its file ("allies"). The band as a
## whole, its orders and its words: allies.gd.

## title, body (vanara.gd LOOKS), tall: metres, holds: weapon, far: true shoots instead of striking,
## hp, dmg: share of the blow's own strength, reach, every: seconds between blows, speed,
## blows: lines of SliceMoves.M, ready: how he stands between them, idle and run: clips,
## child: true keeps out of every fight, behind Angada, watches and warns; nobody strikes at him,
## call: what he does when Angada calls (func _call_<name>), again: seconds until he can do it again,
## feat: that deed in a few words, says: short lines, one is picked.
const KINDS := {
	"chapala": {"title": "Chapala", "look": "chapala", "tall": 1.62, "holds": "spear", "hp": 90.0, "dmg": 0.6, "reach": 2.6, "every": 1.9, "speed": 5.9,
		"blows": ["s1", "s2", "s1", "s3"], "ready": "Spear_Ready", "idle": "Polearm_Idle", "run": "Polearm_Run", "call": "spring", "again": 12.0, "feat": "leaps in with her spear",
		"says": {"join": ["My spear goes with you, prince."], "wait": ["I will wait here."], "come": ["Coming!"], "call": ["Mine!", "From above!"],
			"down": ["My leg! Go on, I will manage."], "up": ["Thank you. I am all right.", "Back on my feet!"], "behind": ["Behind you!", "Angada, your back!"],
			"hush": ["One is quieter than two. I will keep watch here."], "smoke": ["The smoke shuts me out! Hold on, Angada!"], "won": ["They will not come back here."]}},
	"laghu": {"title": "Laghu", "look": "runner", "tall": 1.25, "holds": "sling", "far": true, "child": true, "hp": 65.0, "dmg": 0.45, "reach": 17.0, "every": 4.6, "speed": 6.1,
		"blows": ["k1"], "ready": "Sword_Idle", "idle": "Idle", "run": "Jog_Fwd", "call": "volley", "again": 10.0, "feat": "three quick stones",
		"says": {"join": ["I never miss. Almost never."], "wait": ["Here? All right."], "come": ["Right behind you!"], "call": ["Watch this!", "One, two, three!"],
			"down": ["Ow! I am hit!"], "up": ["That was nothing.", "Do not tell my sister."], "behind": ["Prince, behind you!", "Look out!"],
			"hush": ["I will be quiet as a leaf. Over here."], "smoke": ["I cannot see you! Angada!"], "won": ["Did you see that throw?"]}},
	"hanuman": {"title": "Hanuman", "look": "hanuman", "tall": 1.95, "holds": "gada", "hp": 260.0, "dmg": 1.1, "reach": 2.6, "every": 1.9, "speed": 6.4,
		"blows": ["g1", "g2", "p3", "g4"], "ready": "Gada_Ready", "idle": "Idle", "run": "Jog_Fwd", "call": "mountain", "again": 18.0, "feat": "comes down like a mountain",
		"says": {"join": ["Where you go, I go."], "wait": ["I will be here."], "come": ["At your side."], "call": ["Jai Shri Ram!"],
			"down": ["A moment to breathe, no more."], "up": ["I thank you, son of Vali."], "behind": ["Behind you, Angada!"],
			"hush": ["Go softly. I will wait."], "smoke": ["This smoke cannot hold for ever. Stand firm!"], "won": ["It is done."]}},
	"jambavan": {"title": "Jambavan", "look": "jambavan", "tall": 2.05, "holds": "", "hp": 300.0, "dmg": 1.0, "reach": 2.3, "every": 2.4, "speed": 5.4,
		"blows": ["s2", "g_launch", "s1", "g4"], "ready": "Spear_Ready", "idle": "Idle", "run": "Jog_Fwd", "call": "roar", "again": 16.0, "feat": "roars and draws them to him",
		"says": {"join": ["These old bones still have a fight in them."], "wait": ["Good. I will sit a while."], "come": ["I am coming, child."], "call": ["Come and try an old bear!"],
			"down": ["I was faster when the world was young."], "up": ["Kind of you, child."], "behind": ["Mind your back, child!"],
			"hush": ["A bear does not tiptoe. Go on."], "smoke": ["Patience, Angada. Watch him."], "won": ["Well fought."]}},
	"nila": {"title": "Nila", "look": "chapala", "tall": 1.85, "holds": "", "hp": 200.0, "dmg": 0.7, "reach": 2.3, "every": 2.2, "speed": 5.8, "fires": 7.0,
		"blows": ["s1", "s2", "s1", "g_launch"], "ready": "Spear_Ready", "idle": "Idle", "run": "Jog_Fwd", "call": "fires", "again": 12.0, "feat": "throws three fires",
		"says": {"join": ["Stay close. I'll do the burning."], "wait": ["I'll wait here."], "come": ["Coming!"], "call": ["Mind your fur!"],
			"down": ["I'm all right. Go on!"], "up": ["Good. Where were we?"], "behind": ["Behind you!"],
			"hush": ["I'll keep my fires down."], "smoke": ["I can't see you! Angada!"], "won": ["Is that all of them?"]}},
	"false_nila": {"title": "Nila", "as": "nila", "look": "chapala", "tall": 1.85, "holds": "", "hp": 200.0, "dmg": 0.8, "reach": 2.3, "every": 2.0, "speed": 5.8, "fires": 6.0, "pale": true,
		"blows": ["s1", "s2", "s1", "g_launch"], "ready": "Spear_Ready", "idle": "Idle", "run": "Jog_Fwd", "call": "fires", "again": 12.0, "feat": "throws three fires",
		"says": {"join": ["I am with you, prince."], "wait": ["As you wish."], "come": ["At once, prince."], "call": ["With pleasure, prince."],
			"down": ["It is nothing."], "up": ["You are too kind, prince."], "behind": ["Behind you, prince."],
			"hush": ["As you wish."], "smoke": ["Prince?"], "won": ["Splendid, prince."]}},
}
const SHINES := {"hanuman": Color(1.35, 0.62, 0.2), "jambavan": Color(0.82, 0.86, 0.7)} ## the colour of his streak, so that it is not taken for Angada's
const SLAMS := ["g4"] ## these end on the ground
const REST := 11.0 ## seconds on one knee before he gets up by himself
const TETHER := 17.0 ## never fights farther from Angada than this

var lv: SliceLevel
var band: SliceAllies
var who := ""
var title := ""
var k := {}
var ward: SliceWard ## what rakshasas strike at
var state := "with" ## post (waits to be met), with, wait, apart (a place he must not enter), fight, blow, call, down
var st_t := 0.0
var foe: SliceDemon
var call_cd := 0.0
var post := Vector3.ZERO
var ordered := false ## foe was chosen by Angada
var _cd := 0.0
var _blow := {}
var _slam := false
var _hit := false
var _next := 0
var _way := PackedVector3Array()
var _way_to := Vector3.INF
var _way_t := 0.0
var _moved := Vector3.INF
var _moved_t := 0.0
var _fall := 0.0
var _leap_cd := 0.0
var _left := 0 ## stones still to come of a volley
var _side := 1.0
var _aside := false ## making room for Angada
var _place := Vector3.ZERO ## where he means to stand against his foe
var _place_t := 0.0
var _ill := false ## he stands in somebody's way
var _streak: SliceStreak ## what his weapon leaves in the air


func begin(level_: SliceLevel, who_: String, at: Vector3) -> void:
	lv = level_
	level = level_
	who = who_
	k = KINDS[who]
	if SliceManners.called(k.get("as", who), k.look) == "laghu_lame": # he keeps up, but in a fight he can't dart about
		k = k.merged({"speed": 3.7}, true)
	title = k.title
	set_meta("who", k.get("as", who)) # his own body and his own way of moving, not those of anybody with the same look
	setup(k.look, Color(SliceStory.read("people").get(k.get("as", who), {}).get("tint", "ffffff")))
	radius = 0.62 if PolyGame.on else 0.42 # broader bodies
	position = at
	ward = SliceWard.new().setup(k.hp, 0.42)
	ward.tells = false
	ward.spared = k.get("child", false)
	add_child(ward)
	ward.struck.connect(_struck)
	ward.fell.connect(_go_down)
	_arm()
	_side = -1.0 if band.band.size() % 2 else 1.0


func _arm() -> void:
	var w: Node3D
	match k.holds:
		"spear": w = SliceArsenal.make_spear()
		"sling":
			w = SliceArsenal.make_sling()
			w.get_child(0).rotation.x = PI # hangs from his fist
		"gada": w = (load(AngadaLook.GADA) as PackedScene).instantiate()
	if PolyGame.on: # his own, in flat planes, as big as his hands ask
		if k.holds == "sling":
			for m in SliceActor._all(w, "MeshInstance3D"):
				m.visible = false
			w.get_child(0).add_child(PolyArms.make("sling"))
		elif who in ["chapala", "hanuman", "jambavan"]:
			if w: # the one it takes the place of
				w.free()
			w = PolyArms.make({"chapala": "spear", "hanuman": "gada", "jambavan": "sapling"}[who])
	if w:
		armed = true
		SliceRakshasa.hold(skel, w, "R", 1.0 if PolyGame.on else k.tall / 1.8)
		if not k.get("far", false):
			_streak = SliceStreak.along(w)
			_streak.colour = SHINES.get(who, _streak.colour)


func ready_to_call() -> bool:
	return call_cd <= 0.0 and not state in ["down", "post", "apart", "call"] and not leaping()


func up() -> bool:
	return state != "down"


func _set_state(s: String) -> void:
	if _streak:
		_streak.on = false
	state = s
	st_t = 0.0
	_moved = Vector3.INF
	_moved_t = 0.0


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	st_t += dt
	_cd -= dt
	call_cd -= dt
	_leap_cd -= dt
	var h := lv.hero
	var far := (h.position - position) * Vector3(1, 0, 1)
	eyes.at = h.position + Vector3(0, 1.55, 0) if far.length() < 8.0 and lv._live_demons() == 0 else Vector3.INF
	if not lv.story.talk.is_empty(): # the story moves whoever talks
		facing = rotation.y
		return
	if leaping():
		return
	if state == "down":
		if st_t > REST:
			_get_up(0.35)
		return
	if state != "blow" and state != "call":
		_settle(dt)
	if lv._live_demons() == 0:
		ward.mend(dt * 0.06)
	match state:
		"post":
			play_clip(k.idle, 0.3)
			if far.length() < 6.0 and absf(h.position.y - position.y) < 3.0:
				band.meets(self)
		"blow": _tick_blow(dt)
		"call": call("_call_" + k.call, dt)
		"wait":
			foe = band.pick(self, 6.0)
			if foe:
				_fight(dt)
			else:
				play_clip("Crouch_Idle" if band.quiet else k.idle, 0.3)
				_face(far, dt, 3.0)
		_:
			_choose(dt, h)
	rotation.y = facing


func _choose(dt: float, h: SliceHero) -> void:
	if band.shut_out(self):
		if state != "apart":
			_set_state("apart")
			foe = null
			band.say(self, "smoke" if lv.stage == "boss" else "hush")
		return _keep_out(dt, h)
	if state == "apart":
		_set_state("with")
	if h.dead:
		play_clip(k.idle, 0.3)
		return
	if not ordered or not band.fair(foe):
		ordered = false
		foe = band.pick(self, 13.0)
	if foe and position.distance_to(h.position) < TETHER + 6.0:
		if state != "fight":
			_set_state("fight")
			_cd = minf(_cd, randf_range(0.2, 0.7))
		return _fight(dt)
	if state == "fight":
		_set_state("with")
	_follow(dt, h)


# ------------------------------------------------------------------ walking with him
## Is he the one who shows the way just now?
func leads() -> bool:
	return lv.leader != null and lv.leader.ahead != Vector3.INF and state == "with" and not band.band.is_empty() and band.band[0] == self


func _follow(dt: float, h: SliceHero) -> void:
	var there := h.position
	there.y = lv.world.floor_at(there + Vector3(0, 0.3, 0), 0.0, false).y
	var gap := (there - position) * Vector3(1, 0, 1)
	var far := gap.length()
	var up_there := there.y - position.y
	var low := band.quiet
	# he is up in a tree or in the river: stay near, look up
	if h.mover.state == "swim" or lv.world.height(there.x, there.z) < SliceWorld.WATER + 0.3:
		play_clip(k.idle, 0.3)
		_face(gap, dt, 4.0)
		return
	if low and band.guard_near(position, 10.0) and (not band.guard_near(there, 6.0) or far < 9.0): # not one step nearer to them
		play_clip("Crouch_Idle", 0.25)
		return
	if _leap_cd <= 0.0 and (far > 15.0 or absf(up_there) > 3.0 and far < 15.0 and lv.world.way(position, there).is_empty()):
		if bound_to(there):
			return
	# news to tell: he goes ahead to the place for it and waits there
	var news := lv.story.place_of(who)
	if news != Vector3.INF and not low and h.position.distance_to(news) < 14.0 and position.distance_to(news) < 25.0:
		if ((news - position) * Vector3(1, 0, 1)).length() > 0.7:
			_walk(news, k.speed, dt)
		else:
			_moved = Vector3.INF
			play_clip(k.idle, 0.3)
			_face(gap, dt, 4.0)
		return
	# the first of the band goes ahead on the way to the next goal, waits there and looks back (leader.gd)
	if leads() and not low and far < 16.0:
		var on := lv.leader.ahead
		if h.vel.length() < 1.0 and far > 6.0 or far > 9.5 and (on - position).dot(gap) < 0.0:
			_moved = Vector3.INF
			play_clip(k.idle, 0.3)
			_face(gap, dt, 5.0)
			return
		if ((on - position) * Vector3(1, 0, 1)).length() > 2.5:
			_walk(on, clampf(h.vel.length() * 1.2, k.speed, 11.0), dt)
			return
	# each keeps to his own side of him, a step behind
	var side := gap.normalized().cross(Vector3.UP) * _side
	var go := there + side * 1.6
	var near := 3.4 + 0.9 * band.band.find(self)
	var walking := state == "with" and _moved != Vector3.INF
	if far > near + (0.0 if walking else 1.3):
		var pace: float = k.speed * (1.0 if far < 4.8 else 1.12 if far < 8.0 else 1.25)
		# whatever lets him run faster (light arms, honey, a gift) must not leave them behind
		pace = clampf(h.vel.length() * (1.0 if far < 4.8 else 1.12 if far < 8.0 else 1.3), pace, 11.0)
		if h.vel.length() < 3.0 and far < 6.0:
			pace = 2.6
		if low:
			pace = minf(pace, 2.7 if far < 9.0 else 4.2)
		_walk(go if far > 5.0 else there, pace, dt, low)
	elif far < (2.4 if _aside else 1.8): # never against him: two steps away, to his own side
		_aside = true
		var off := -gap.normalized() if far > 0.2 else Vector3.RIGHT.rotated(Vector3.UP, h.facing) * _side
		_walk(position + (off * 2.0 - side * 0.6), 4.2 if h.vel.length() > 3.0 else 2.4, dt, low)
	else:
		_aside = false
		_moved = Vector3.INF
		play_clip("Crouch_Idle" if low else k.idle, 0.3)
		if far > 1.5:
			_face(gap, dt, 3.0)


## A place he may not enter: outside the smoke, or away from the quiet errand.
func _keep_out(dt: float, h: SliceHero) -> void:
	var w := lv.world
	if lv.stage == "boss" and w.ring_r > 0.0:
		var from := Vector3(w.ring_c.x, 0, w.ring_c.y)
		var out := (position - from) * Vector3(1, 0, 1)
		if out.length() < w.ring_r + 0.8 and _leap_cd <= 0.0:
			out = out.normalized() if out.length() > 0.2 else Vector3.FORWARD
			for i in 9: # the nearest free place outside
				var q := from + out.rotated(Vector3.UP, (i + 1) / 2 * 0.35 * (1 if i % 2 else -1)) * (w.ring_r + 2.4)
				var at := _stand_there(q)
				if at != Vector3.INF:
					_bound(at)
					return
			_leap_cd = 1.0
	play_clip("Crouch_Idle" if lv.stage != "boss" else k.idle, 0.3)
	_face((h.position - position) * Vector3(1, 0, 1), dt, 3.0)


func _face(to: Vector3, dt: float, rate: float) -> void:
	if to.length() > 0.1:
		facing = lerp_angle(facing, atan2(to.x, to.z), clampf(rate * dt, 0, 1))


## One step towards a place, round what stands in between.
func _walk(to: Vector3, pace: float, dt: float, low := false) -> void:
	var w := lv.world
	var v := (to - position) * Vector3(1, 0, 1)
	w.shy = true # he knows a pit when he sees one
	if v.length() > 1.2 and not w.open_way(position, to):
		if lv.elapsed > _way_t or _way_to.distance_to(to) > 2.5:
			_way = w.way(position, to)
			_way_to = to
			_way_t = lv.elapsed + randf_range(0.7, 1.1)
		while _way.size() > 0 and Vector2(_way[0].x - position.x, _way[0].z - position.z).length() < 0.5:
			_way.remove_at(0)
		if _way.size() > 0:
			v = (_way[0] - position) * Vector3(1, 0, 1)
	else:
		_way = PackedVector3Array()
	_face(v, dt, 10.0)
	var before := position
	var p: Vector3 = w.walk(position, position + v.limit_length(1.0).normalized() * minf(pace * dt, v.length()), radius).p
	w.shy = false
	position = Vector3(p.x, position.y, p.z)
	var went := (position - before).length() / maxf(dt, 0.0001)
	if low:
		play_clip("Crouch_Fwd", 0.2, clampf(went / 1.9, 0.5, 2.2))
	elif pace < 3.1:
		play_clip("Walk", 0.2, clampf(went / (1.6 if manner == "" else 1.4 * model.scale.x), 0.4, 2.0))
	else:
		play_clip(k.run, 0.18, clampf(went / 4.3, 0.5, 1.5) if manner == "" else clampf(went / (3.6 * model.scale.x), 0.5, 2.6))
	# held up by something: over it
	_moved_t += dt
	if _moved == Vector3.INF:
		_moved = position
		_moved_t = 0.0
	elif _moved_t > 0.9:
		if position.distance_to(_moved) < 0.5 and _leap_cd <= 0.0 and v.length() > 1.5:
			bound_to(to)
		_moved = position
		_moved_t = 0.0


## Feet on the ground.
func _settle(dt: float) -> void:
	var y: float = lv.world.floor_at(position + Vector3(0, 0.1, 0), 0.6, false).y
	if position.y - y > 0.4:
		_fall += 26.0 * dt
		y = maxf(y, position.y - _fall * dt)
	else:
		_fall = 0.0
	position.y = y


func nudge(v: Vector3) -> void:
	if leaping() or state == "down":
		return
	var p: Vector3 = lv.world.walk(position, position + v, radius).p
	position = Vector3(p.x, position.y, p.z)


# ------------------------------------------------------------------ through the trees
## Can he stand here? The spot, or INF.
func _stand_there(q: Vector3) -> Vector3:
	var w := lv.world
	if w.country.wet(q.x, q.z) > -1.5 or w.rim(q.x, q.z) > SliceCountry.HILLS - 2.0 or w.pond_at(q.x, q.z) > -0.3 or w.grad(q.x, q.z).length() > 0.85:
		return Vector3.INF
	q.y = w.height(q.x, q.z)
	if q.y < SliceWorld.WATER + 0.4 or w.in_stone(q + Vector3(0, 0.6, 0)) or w.collide(q, 0.5).n != Vector3.ZERO:
		return Vector3.INF
	if w.ring_r > 0.0 and Vector2(q.x, q.z).distance_to(w.ring_c) < w.ring_r + 0.5:
		return Vector3.INF
	return q


## A free place round p for him to come down on, on his own side if there is one.
func spot_by(p: Vector3) -> Vector3:
	var back := (position - p) * Vector3(1, 0, 1)
	back = back.normalized() if back.length() > 0.5 else Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
	for r in [2.6, 4.0, 5.5]:
		for i in 10:
			var q := _stand_there(p + back.rotated(Vector3.UP, (i + 1) / 2 * TAU / 10.0 * (1 if i % 2 else -1)) * r)
			if q != Vector3.INF and absf(q.y - p.y) < 3.5 and not (band.quiet and band.guard_near(q, 7.0)):
				return q
	return Vector3.INF


func bound_to(p: Vector3) -> bool:
	_leap_cd = 1.2
	var at := spot_by(p)
	if at == Vector3.INF:
		return false
	_bound(at)
	return true


## In one long leap, or in two over a tree on the way.
func _bound(at: Vector3, secs := 0.0) -> void:
	_leap_cd = 1.6
	_moved = Vector3.INF
	stop_action()
	var far := position.distance_to(at)
	lv.rustle(position + Vector3(0, 3.0, 0), 0.5)
	leap(at, 0.0, secs if secs > 0.0 else clampf(0.55 + far * 0.035, 0.6, 1.7), func():
		position = at
		facing = rotation.y
		SliceFx.burst(lv, at + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.5)
		lv.audio.play_at("step", at, -6.0, 1.1))


# ------------------------------------------------------------------ fighting
func _fight(dt: float) -> void:
	var to := (foe.position - position) * Vector3(1, 0, 1)
	var far := to.length()
	var rise := foe.position.y - position.y
	if k.get("far", false):
		return _shoot_from_afar(to, far, dt)
	if absf(rise) > 2.2 or far > 9.0:
		if _leap_cd <= 0.0 and (absf(rise) > 2.2 or far > 12.0) and bound_to(foe.position):
			return
	_fire_t -= dt
	if k.has("fires") and _fire_t <= 0.0 and band.fair(foe):
		_fire_t = float(k.fires) * randf_range(0.85, 1.2)
		return _throw_fires(1)
	# to a place where he is in nobody's way
	_place_t -= dt
	if _place_t <= 0.0:
		_place_t = 0.35
		_ill = band.ill_placed(self, foe, position) > (0.9 if _ill else 1.5)
		if _ill or far > k.reach + foe.radius - 0.5:
			_place = band.place_at(self, foe)
	if _ill and absf(rise) < 1.7 and far < 6.0 and (_place - position).length() > 0.35:
		var by := _round_him(_place)
		_walk(by, k.speed * 0.75, dt)
		return
	if far > k.reach + foe.radius - 0.5:
		_walk(_place if far < 6.0 else foe.position, k.speed * (1.0 if _cd < 0.6 or far > 4.5 else 0.45), dt)
		return
	_face(to, dt, 10.0)
	if _cd <= 0.0 and absf(rise) < 1.7:
		_strike()
	elif _cd > 0.7 and far < k.reach - 0.3: # a step back and round him
		var p: Vector3 = lv.world.walk(position, position + (-to.normalized() + to.normalized().cross(Vector3.UP) * _side * 1.4).normalized() * 1.5 * dt, radius).p
		position = Vector3(p.x, position.y, p.z)
		play_clip("Walk", 0.2, -1.0)
	else:
		play_clip(k.get("ready", k.idle), 0.2)


## The way to a place on the other side of the foe goes round him.
func _round_him(p: Vector3) -> Vector3:
	var a := (position - foe.position) * Vector3(1, 0, 1)
	var b := (p - foe.position) * Vector3(1, 0, 1)
	var turn := a.signed_angle_to(b, Vector3.UP)
	if absf(turn) < 0.7:
		return p
	return foe.position + a.normalized().rotated(Vector3.UP, 0.6 * signf(turn)) * maxf(b.length(), foe.radius + 1.0)


## A child in a fight: always behind Angada, well away from every blow. From there he looks on and now and then
## lets a stone go.
func _keep_back(to: Vector3, far: float, dt: float) -> void:
	var h := lv.hero
	var near := INF
	var danger := Vector3.ZERO ## away from all who are close, the closest counting most
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and d.visible and not d.unaware():
			var off: Vector3 = (position - d.position) * Vector3(1, 0, 1)
			near = minf(near, off.length())
			danger += off.normalized() / maxf(off.length(), 0.5)
	var home := (h.position - position) * Vector3(1, 0, 1)
	_place_t -= dt
	if _place_t <= 0.0:
		_place_t = 0.4
		var behind := h.position - to_foe_from(h.position) * 6.0 + danger.normalized() * 1.5
		var wrong := near < 6.5 or home.length() > 10.0 or to.normalized().dot(home.normalized()) < 0.0 and far < 9.0
		_ill = wrong or _ill and (behind - position).length() > 1.5 and near < 9.0
		if _ill:
			_place = lv.world.collide(behind, 0.45).p
	if _ill and ((_place - position) * Vector3(1, 0, 1)).length() > 0.6:
		_walk(_round_him(_place) if far < 5.0 else _place, k.speed, dt)
		return
	_moved = Vector3.INF
	_face(to, dt, 7.0)
	play_clip(k.get("ready", k.idle) if manner != "" else k.idle, 0.25)
	if _cd <= 0.0 and near > 5.0 and far < k.reach and lv.world.sees(position + Vector3(0, tall() * 0.85, 0), foe.position + Vector3(0, 1.2, 0)):
		_strike()


func to_foe_from(p: Vector3) -> Vector3:
	return ((foe.position - p) * Vector3(1, 0, 1)).normalized()


func _shoot_from_afar(to: Vector3, far: float, dt: float) -> void:
	if ward.spared:
		return _keep_back(to, far, dt)
	var sees := lv.world.sees(position + Vector3(0, tall() * 0.85, 0), foe.position + Vector3(0, 1.2, 0))
	if far > k.reach or not sees:
		_walk(foe.position, k.speed, dt)
	elif far < 5.0: # away from him, but never far from Angada
		var home := (lv.hero.position - position) * Vector3(1, 0, 1)
		var away := -to.normalized()
		if home.length() > 7.0:
			away = (away + home.normalized() * 1.5).normalized()
		_walk(position + away * 3.0, k.speed * 0.8, dt)
		if _cd <= -1.2:
			_strike()
	else:
		_face(to, dt, 9.0)
		play_clip(k.get("ready", k.idle) if manner != "" else k.idle, 0.2)
		if _cd <= 0.0:
			_strike()


func _line(id: String) -> Dictionary:
	return SliceMoves.M[id].merged(SliceManners.blow(manner, id), true)


func _strike(id := "") -> void:
	if id == "":
		id = k.blows[_next % k.blows.size()]
		_next += 1
	_blow = _line(id)
	_slam = id in SLAMS
	_hit = false
	_set_state("blow")
	var sp: float = _blow.snap * 0.8
	play_action(_blow.clip, sp, 0.1)
	anim.seek(_blow.from, true)
	action_left = (_blow.to - _blow.from) / sp


func _tick_blow(dt: float) -> void:
	var sp: float = _blow.snap * 0.8
	if band.fair(foe):
		_face((foe.position - position) * Vector3(1, 0, 1), dt, 8.0)
	var till: float = (_blow.hit - _blow.from) / sp - st_t # seconds until it lands
	if _streak:
		_streak.on = till < 0.16 and till > -0.12
	if not _hit and till <= 0.0:
		_hit = true
		if band.fair(foe):
			if k.get("far", false):
				band.throw_stone(self, foe, 11.0 * k.dmg, "down" if _left == 1 and not foe.heavy() else "")
			else:
				lv.audio.play_at(_blow.sound, position, -8.0, 1.1)
				var gap := (foe.position - position) * Vector3(1, 0, 1)
				if gap.length() < k.reach + foe.radius + 0.5 and absf(foe.position.y - position.y) < 2.2:
					# no more than one of his blows in a row may throw them: Angada must reach them, too
					band.hurt(self, foe, _blow.dmg * k.dmg, minf(_blow.power, 1.2), "", 1.5 if _slam else 1.0)
				if _slam: # the ground answers, but not so loudly as to Angada
					var on := position + forward() * 1.3
					lv._dust_skirt(Vector3(on.x, position.y, on.z), 0.35)
	if st_t >= (_blow.to - _blow.from) / sp:
		stop_action()
		if _left > 0:
			_left -= 1
		if _left > 0:
			var other := band.pick(self, 14.0, foe)
			foe = other if other else foe
			if band.fair(foe):
				return _strike()
			_left = 0
		_cd = k.every * randf_range(0.8, 1.25)
		_rejoin()


# ------------------------------------------------------------------ when Angada calls
func called(at: SliceDemon) -> void:
	foe = at
	ordered = true
	call_cd = k.again
	stop_action()
	band.say(self, "call")
	SliceFx.burst(lv, position + Vector3(0, 1.0, 0), "embers", Vector3.UP, 0.5)
	match k.call:
		"volley":
			_left = 3
			_strike()
		"fires":
			_throw_fires(3)
		"roar":
			_set_state("call")
			play_action("Power_Burst", 1.6, 0.15)
			_hit = false
		_:
			_set_state("call")
			_hit = false
			var by := (position - at.position) * Vector3(1, 0, 1)
			by = by.normalized() if by.length() > 0.1 else -at.forward()
			var to: Vector3 = lv.world.collide(at.position + by * (at.radius + 1.0), radius).p
			to.y = lv.world.floor_at(at.position + Vector3(0, 0.6, 0), 0.0, false).y
			_leap_cd = 1.6
			lv.rustle(position + Vector3(0, 3, 0), 0.4)
			leap(to, 0.0, clampf(0.4 + position.distance_to(to) * 0.03, 0.45, 0.9))


## Chapala: down on him with the spear.
func _call_spring(_dt: float) -> void:
	if not _hit:
		_hit = true
		facing = rotation.y
		play_action("Spear_Thrust", 1.6, 0.05)
		anim.seek(0.3, true)
		action_left = 0.5
		if band.fair(foe) and foe.position.distance_to(position) < 3.4:
			band.hurt(self, foe, 26.0, 2.2, "down")
			lv.kick(0.15)
		st_t = 0.0
	elif st_t > 0.5:
		_after_call()


## Hanuman: the ground feels it.
func _call_mountain(_dt: float) -> void:
	if not _hit:
		_hit = true
		facing = rotation.y
		play_action("Land_Hero", 1.2, 0.04)
		lv.ground_impact(position, 1.7)
		for d in lv.demons.duplicate():
			if band.fair(d) and d.position.distance_to(position) < 4.4 + d.radius:
				band.hurt(self, d, 34.0, 2.6, "down")
		st_t = 0.0
	elif st_t > 0.8:
		_after_call()


var _fire_t := 2.0


## Nila, the son of Agni: fire out of his bare hands. The one who only wears his face throws a pale, cold fire.
func _throw_fires(n: int) -> void:
	_set_state("call")
	_hit = true
	st_t = 0.0
	play_action("Power_Burst", 1.8, 0.1)
	var at: Array = lv.demons.filter(func(d): return band.fair(d) and d.position.distance_to(position) < 14.0)
	at.sort_custom(func(a, b): return a == foe or b != foe and a.position.distance_to(position) < b.position.distance_to(position))
	var pale: bool = k.get("pale", false)
	for i in mini(n, at.size()):
		var d: SliceDemon = at[i]
		var ball := Node3D.new()
		lv.add_child(ball)
		var f := SliceFx.particles(16, 0.5, 0.8, SliceFx.tongues(Color(0.35, 1.0, 0.75) if pale else Color(1.55, 0.50, 0.07)), preload("res://slice/allies/ember.tres"))
		f.local_coords = false
		ball.add_child(f)
		var from := position + Vector3(0, 1.3, 0) + forward() * 0.5
		ball.position = from
		var tw := ball.create_tween()
		tw.tween_interval(0.25 + i * 0.16)
		tw.tween_method(func(t: float) -> void:
			var to: Vector3 = d.position + Vector3(0, 0.9, 0) if is_instance_valid(d) else ball.position
			ball.position = from.lerp(to, t) + Vector3(0, sin(t * PI) * 1.6, 0), 0.0, 1.0, 0.45)
		tw.tween_callback(func() -> void:
			lv.audio.play_at("ignite", ball.position, -6.0, 1.3 if pale else 1.0)
			if pale:
				SliceBits.of(lv).throw("glow", 22, ball.position, {"spread": 180.0, "speed": [1.0, 3.4], "fall": -0.4, "drag": 1.5, "life": [0.3, 0.7], "size": [0.06, 0.16], "colours": [Color(0.5, 1.9, 1.3)]})
			else:
				SliceFx.burst(lv, ball.position, "embers", Vector3.UP, 1.4)
			if is_instance_valid(self) and band.fair(d):
				band.hurt(self, d, 13.0, 0.8, "")
			ball.queue_free())


func _call_fires(_dt: float) -> void:
	if st_t > 0.7:
		_after_call()


## Jambavan: they stagger, and then they all want him.
func _call_roar(_dt: float) -> void:
	if not _hit and st_t > 0.45:
		_hit = true
		lv.audio.play_at("roar", position, 2.0, 0.8)
		lv.kick(0.3)
		SliceFx.burst(lv, position + Vector3(0, 0.2, 0), "dust", Vector3.UP, 1.6)
		for d in lv.demons.duplicate():
			if band.fair(d) and d.position.distance_to(position) < 10.0:
				band.hurt(self, d, 6.0, 2.0, "")
				d.hate(ward, 8.0)
	elif st_t > 1.5:
		_after_call()


func _after_call() -> void:
	stop_action()
	_cd = 0.8
	_rejoin()


func _rejoin() -> void:
	_set_state("wait" if band.waiting else "with")


# ------------------------------------------------------------------ hurt
func _struck(_share: float) -> void:
	lv.audio.play_at("hurt", position, -6.0, 1.35 if k.tall < 1.8 else 0.8)
	SliceFx.burst(lv, position + Vector3(0, 1.1, 0), "dust", Vector3.UP, 0.4)
	if not state in ["blow", "call", "down"] and not leaping():
		play_action("Hit_Chest", 1.4, 0.06)


func _go_down() -> void:
	if leaping():
		_path.clear()
	_left = 0
	foe = null
	ordered = false
	_set_state("down")
	stop_action()
	position.y = lv.world.floor_at(position + Vector3(0, 0.6, 0), 0.0, false).y
	play_action("Land_Hero", 0.9, 0.2)
	anim.seek(0.3, true)
	action_left = 999.0
	band.say(self, "down", true)


## Angada gives him a hand.
func helped() -> void:
	band.helped_up = true
	_get_up(0.7)
	lv.audio.play_at("bell", position, -12.0)
	SliceFx.burst(lv, position + Vector3(0, 0.6, 0), "embers", Vector3.UP, 0.4)


func _get_up(share: float) -> void:
	ward.hp = 0.0
	ward.mend(share)
	stop_action()
	play_clip(k.idle, 0.3)
	_cd = 1.0
	_rejoin()
	band.say(self, "up", true)


func _process(dt: float) -> void:
	super(dt)
	if state == "down" and action == "Land_Hero" and anim.current_animation_position > 0.62: # stays on one knee
		anim.speed_scale = 0.001
	elif anim.speed_scale < 0.01:
		anim.speed_scale = 1.0
