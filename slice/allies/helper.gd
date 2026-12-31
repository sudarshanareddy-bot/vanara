class_name SliceHelper
extends Node
## Somebody of the story, of the crowd or on the road with Angada who can fight: when rakshasas come
## near he takes up his weapon, goes for them, and walks back to his place when it is over. He is no
## companion (allies/): he does not follow, and he stays near where he stood.
##   SliceHelper.of(figure, level, who)   null for those who do not fight
##   helper.tick(dt)                      true while he fights or walks back; then nobody else moves him

## how he fights: sapling (a young tree), gada, spear, sling, bow
const WAYS := {"hanuman": "gada", "sugriva": "gada", "vibhishana": "gada", "jambavan": "sapling", "bear": "sapling", "nila": "sapling", "nala": "sapling",
	"chapala": "spear", "laghu": "sling", "rama": "bow", "lakshmana": "bow", "dadhimukha": "sapling",
	"soldier": "spear", "scout": "sling", "messenger": "sling", "hillman1": "sapling", "hillman2": "sling", "worker1": "sapling", "worker2": "sling", "worker3": "sapling"}
const BLOWS := {"gada": ["g1", "g2", "g4"], "sapling": ["s2", "s1", "g4"], "spear": ["s1", "s2", "s3"], "sling": ["k1"], "bow": []}
const READY := {"gada": "Gada_Ready", "sapling": "Spear_Ready", "spear": "Spear_Ready"}
const SEES := 11.0 ## so near his place a rakshasa must come
const LEASH := 9.0 ## and so far he goes from it
const AT_ONCE := 4 ## of the crowd fight at the same time
const DRAW := 1.6 ## how fast a bow is raised and drawn

static var _busy: Array = [] ## all who fight at this moment

var lv: SliceLevel
var fig: SliceVanara
var way := ""
var foe: SliceDemon
var ward: SliceWard ## what rakshasas may strike at; the princes have none, nobody reaches them
var fighting := false
var hits := 0 ## for checks
var _home := Transform3D()
var _weapon: Node3D
var _cd := 0.0
var _next := 0
var _blow := {}
var _t := 0.0
var _hit := false
var _down := 0.0
var _look_t := 0.0
var _back_t := 0.0
var _road := PackedVector3Array()
var _road_t := 0.0


static func of(figure: SliceVanara, level: SliceLevel, who := "", own: SliceWard = null) -> SliceHelper:
	var old := figure.get_node_or_null("Helper") as SliceHelper
	if old:
		return old
	if who == "":
		who = figure.get_meta("who", "")
	if not WAYS.has(who) or figure.scale.x > 1.5 or figure.scale.x < 0.75 or figure.dead:
		return null
	var h := SliceHelper.new()
	h.name = "Helper"
	h.lv = level
	h.fig = figure
	h.way = WAYS[who]
	figure.add_child(h)
	if own:
		h.ward = own
	elif h.way != "bow":
		h.ward = SliceWard.new().setup(140.0, 0.42)
		h.ward.tells = false
		figure.add_child(h.ward)
		h.ward.fell.connect(h._go_down)
	return h


func _exit_tree() -> void:
	_busy.erase(self)


## Is there somebody for him to fight?
func _pick() -> SliceDemon:
	var from := _home.origin if fighting else fig.position
	var his := lv.allies.busy_with()
	var best: SliceDemon = null
	var least := INF
	for d in lv.demons:
		if not lv.allies.fair(d) or absf(d.position.y - from.y) > 3.0:
			continue
		if d.dead:
			continue
		var gap: float = d.position.distance_to(from)
		if gap > (SEES + 9.0 if way in ["sling", "bow"] else SEES):
			continue
		var cost: float = d.position.distance_to(fig.position) + (6.0 if d == his else 0.0) - (4.0 if ward and d.prey == ward else 0.0) - (2.0 if d == foe else 0.0)
		for o in _busy:
			if is_instance_valid(o) and o != self and o.foe == d:
				cost += 5.0
		if cost < least:
			least = cost
			best = d
	return best


func tick(dt: float) -> bool:
	if lv.stage in ["boss", "won"] or lv.mode != "play" or lv.hero.dead or not lv.story.talk.is_empty() or fig.leaping():
		if fighting:
			_rest()
		return false
	_cd -= dt
	_t += dt
	if _down > 0.0:
		_down -= dt
		fig.play_clip("Idle_Hurt", 0.25)
		if _down <= 0.0:
			ward.mend()
		return true
	if not _blow.is_empty():
		_strike_on(dt)
		return true
	_look_t -= dt
	if _look_t <= 0.0 or foe and not lv.allies.fair(foe):
		_look_t = 0.4
		foe = null
		if fighting or _free_place():
			foe = _pick()
		if foe and not fighting:
			_take_up()
	if foe:
		_back_t = 0.0
		_go_for(dt)
	elif fighting:
		return _go_home(dt)
	return fighting


func _free_place() -> bool:
	_busy = _busy.filter(func(o): return is_instance_valid(o))
	return _busy.size() < AT_ONCE


func _take_up() -> void:
	fighting = true
	_busy.append(self)
	_home = fig.transform
	_cd = randf_range(0.2, 0.8)
	fig.stop_action()
	if _weapon == null:
		var side := "L" if way == "bow" else "R"
		if way == "bow":
			if not fig.anim.has_animation("Bow_Draw"):
				SliceRakshasa._bow_clips(fig.anim.get_animation_library(""), fig.skel)
			fig.skel.set_meta("player", fig.anim)
			_weapon = SliceRakshasa.give(fig.skel, "bow", side)
		else:
			_weapon = PolyArms.make(way) if PolyGame.on else SliceArsenal.make_spear() if way in ["spear", "sapling"] else (load(AngadaLook.GADA) as PackedScene).instantiate() as Node3D
			if way == "sling" and not PolyGame.on:
				_weapon.visible = false
			SliceRakshasa.hold(fig.skel, _weapon, side)
	_weapon.visible = true
	fig.armed = way != "bow" and way != "sling"


func _rest() -> void:
	fighting = false
	foe = null
	_blow = {}
	_busy.erase(self)
	fig.armed = false
	fig.stop_action()
	if _weapon:
		_weapon.visible = false
	fig.skel.remove_meta("aim_at")


func _face(to: Vector3, dt: float, rate := 9.0) -> void:
	if to.length() > 0.1:
		fig.rotation.y = lerp_angle(fig.rotation.y, atan2(to.x, to.z), clampf(rate * dt, 0, 1))
		fig.facing = fig.rotation.y


func _walk(to: Vector3, pace: float, dt: float) -> void:
	var v := (to - fig.position) * Vector3(1, 0, 1)
	var gap := v.length()
	if gap > 1.5 and not lv.world.open_way(fig.position, to):
		if lv.elapsed > _road_t:
			_road = lv.world.way(fig.position, to)
			_road_t = lv.elapsed + randf_range(0.7, 1.0)
		while _road.size() > 0 and Vector2(_road[0].x - fig.position.x, _road[0].z - fig.position.z).length() < 0.5:
			_road.remove_at(0)
		if _road.size() > 0:
			v = (_road[0] - fig.position) * Vector3(1, 0, 1)
	_face(v, dt, 10.0)
	var p: Vector3 = lv.world.walk(fig.position, fig.position + v.normalized() * minf(pace * dt, gap), 0.45).p
	fig.position = Vector3(p.x, lv.world.floor_at(p + Vector3(0, 0.6, 0), 0.0, false).y, p.z)
	if pace > 3.0:
		fig.play_clip("Jog_Fwd", 0.2, pace / fig.stride)
	else:
		fig.play_clip("Walk", 0.25, pace / 1.6)


func _go_for(dt: float) -> void:
	var to := (foe.position - fig.position) * Vector3(1, 0, 1)
	var far := to.length() - foe.radius
	fig.eyes.at = foe.position + Vector3(0, minf(foe.tall() * 0.8, 1.7), 0)
	if way in ["bow", "sling"]:
		var sees := lv.world.sees(fig.position + Vector3(0, fig.tall() * 0.8, 0), foe.position + Vector3(0, 1.2, 0))
		if not sees and fig.position.distance_to(_home.origin) < LEASH:
			return _walk(foe.position, 4.4, dt)
		if far < 3.5 and way == "sling" and fig.position.distance_to(_home.origin) < LEASH: # out of reach first
			return _walk(fig.position - to.normalized() * 2.0, 4.0, dt)
		_face(to, dt, 6.0)
		fig.play_clip("Idle", 0.25)
		if _cd <= 0.0 and sees:
			_strike()
		return
	if far > 1.7:
		if foe.position.distance_to(_home.origin) < LEASH + 2.0:
			_walk(foe.position, 4.8 if far > 2.6 else 3.2, dt)
		else:
			_face(to, dt)
			fig.play_clip(READY[way], 0.25)
		return
	_face(to, dt)
	if _cd <= 0.0:
		_strike()
	elif far < 0.7: # not nose to nose
		var p: Vector3 = lv.world.walk(fig.position, fig.position - to.normalized() * 1.4 * dt, 0.45).p
		fig.position = Vector3(p.x, fig.position.y, p.z)
		fig.play_clip("Walk", 0.2, -1.0)
	else:
		fig.play_clip(READY[way], 0.2)


func _strike() -> void:
	_t = 0.0
	_hit = false
	if way == "bow":
		_blow = {"clip": "Bow_Draw", "from": 0.0, "hit": 1.05, "to": 1.7, "snap": DRAW}
		fig.skel.set_meta("aim_at", foe.position + Vector3(0, minf(foe.tall() * 0.6, 1.6), 0))
	else:
		var id: String = BLOWS[way][_next % BLOWS[way].size()]
		_next += 1
		_blow = SliceMoves.M[id].merged(SliceManners.blow(fig.manner, id), true)
	var sp: float = _blow.snap * (1.0 if way == "bow" else 0.8)
	fig.play_action(_blow.clip, sp, 0.12)
	fig.anim.seek(_blow.from, true)
	fig.action_left = (_blow.to - _blow.from) / sp


func _strike_on(dt: float) -> void:
	var sp: float = _blow.snap * (1.0 if way == "bow" else 0.8)
	var good := lv.allies.fair(foe)
	if good:
		_face((foe.position - fig.position) * Vector3(1, 0, 1), dt, 7.0)
		if way == "bow":
			fig.skel.set_meta("aim_at", foe.position + Vector3(0, minf(foe.tall() * 0.6, 1.6), 0))
	if not _hit and _t >= (_blow.hit - _blow.from) / sp:
		_hit = true
		if way == "bow" or way == "sling":
			if good:
				_shoot(foe)
		else:
			lv.audio.play_at(_blow.sound, fig.position, -10.0, 1.1)
			if good and fig.position.distance_to(foe.position) < 2.9 + foe.radius:
				_hurt(foe, _blow.dmg * 0.55, minf(_blow.power, 1.2))
	if _t >= (_blow.to - _blow.from) / sp:
		_blow = {}
		fig.stop_action()
		_cd = {"bow": 2.2, "sling": 1.7}.get(way, 1.3) * randf_range(0.8, 1.3)


func _shoot(at: SliceDemon) -> void:
	var from := fig.position + Vector3(0, fig.tall() * 0.83, 0) + Vector3(sin(fig.rotation.y), 0, cos(fig.rotation.y)) * 0.5
	var to := at.position + Vector3(0, minf(at.tall() * 0.6, 1.6), 0)
	var b := Node3D.new()
	if way == "bow":
		var m := SliceRakshasa.weapon("arrow")
		m.rotation.x = PI / 2
		b.add_child(m)
	else:
		var s := MeshInstance3D.new()
		var q := SphereMesh.new()
		q.radius = 0.09
		q.height = 0.16
		q.radial_segments = 8
		q.rings = 5
		s.mesh = q
		s.material_override = SliceArsenal._mat(Color(0.42, 0.38, 0.33), 0.9)
		b.add_child(s)
	lv.add_child(b)
	b.global_position = from
	b.look_at(to, Vector3.UP, true)
	lv.audio.play_at("swing2", from, -9.0, 1.5)
	var tw := b.create_tween()
	tw.tween_property(b, "global_position", to, from.distance_to(to) / (38.0 if way == "bow" else 24.0))
	tw.tween_callback(func() -> void:
		if is_instance_valid(self) and lv.allies.fair(at):
			_hurt(at, 34.0 if way == "bow" else 7.0, 1.2 if way == "bow" else 0.6)
		b.queue_free())


## The last blow is Angada's while he is in the fight; if he is elsewhere they end it themselves.
func _hurt(d: SliceDemon, amount: float, power: float) -> void:
	hits += 1
	d.ally_hit(ward, amount * randf_range(0.9, 1.1), fig.position, power, "", way == "bow" or d.position.distance_to(lv.hero.position) > 7.0)
	var at := d.global_position + Vector3(0, minf(d.tall() * 0.62, 1.5), 0)
	SliceFx.burst(lv, at, SliceOutlaws.struck(d), ((d.global_position - fig.global_position) * Vector3(1, 0, 1)).normalized() + Vector3.UP * 0.5, 0.7)
	SliceBits.of(lv).star(at + (lv.cam.global_position - at).normalized() * 0.35, 0.34)
	lv.audio.play_at("hit%d" % (randi() % 3), d.global_position, -10.0, 1.15)


## Struck down: a while on one knee, nobody of them dies.
func _go_down() -> void:
	_blow = {}
	_down = 7.0
	fig.stop_action()


func _go_home(dt: float) -> bool:
	_back_t += dt
	fig.eyes.at = Vector3.INF
	if _back_t < 0.8: # looks round first
		fig.play_clip(READY.get(way, "Idle"), 0.3)
		return true
	var to := (_home.origin - fig.position) * Vector3(1, 0, 1)
	if to.length() > 0.25 and _back_t < 14.0:
		_walk(_home.origin, 4.4 if to.length() > 5.0 else 1.6, dt)
		return true
	_rest()
	return false
