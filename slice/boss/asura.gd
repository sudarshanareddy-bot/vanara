extends SliceGiant
## The Asura of the Dead Forest, as tall as a hill: the last question of Varuna's rain, all three steps of it. One stage each:
##   1 "print"  where rain has softened the ground his foot sinks in; he props himself up on one hand, and it can be struck
##   2 "roots"  the roots that Angada woke on the sleeper still hang on his arm and his flank. Rain that stays over him wakes
##              first the one, then the other; they grow into the ground and hold his arm, and he can be climbed
##   3 "ring"   the walking rain is led round him. When the ring of soft ground is closed he sinks to the chest, and one
##              blow with the open hand on his throat ends it (Kishkindha Kanda 48). By then the dead river has risen in
##              his own bed (extras/giants_bed.gd): whoever lures him in there finds half of the ring soft already
## In the file: "asks" of a stage: print, roots or ring; "soft": seconds the ground stays soft; "needs": seconds of rain a root needs.
## No kneeling and no last words: he falls, and the level goes on (extras/one_blow.gd).

const BINS := 12 ## the ring is asked for in so many pieces,
const GOALS := {"print": "Let rain soften the ground where he treads. When he sinks in, strike his hand",
	"roots": "Rain on the dead roots that hang on him. When they hold him, climb to the wound",
	"ring": "Lead the rain in a ring round him. When he sinks in, climb to his throat"}
## The same as short steps for the hand (guide.gd): the second line once he is caught, or the ground is soft.
const LISTS := {"print": ["Let it rain where he treads:  [s_gift], then hold [s_attack]", "Step aside. When he sinks in, strike his hand  [s_attack]"],
	"roots": ["Rain on the dead roots that hang on him:  [s_gift], then hold [s_attack]", "The roots hold him. Climb up to the wound"],
	"ring": ["Lead the rain in a ring round him:  [s_gift], then hold [s_attack]", "He sinks in. Climb up to his throat"]}
const CLOSED := 10 ## and so many must be wet at once

var _soft: Array = [] ## {at, t}: ground that rain has softened
var _wet: Array = [] ## seconds each piece of the ring round him stays soft
var _root := [0.0, 0.0] ## how far the roots on arm and flank have grown, 0 to 1
var _vines: Array = [] ## what is seen of them
var _anchor: SliceVines
var _ring_marks: Array = []
var _hint := 0.0
var _hints := 0


func prepare(p: Dictionary, a: SliceArena, from_stage := 0) -> void:
	super(p, a, from_stage)
	foot_fell.connect(_trod)
	_wet.resize(BINS)
	_wet.fill(0.0)
	for q in [["DEF-forearm.R", 0.17], ["DEF-hips", 0.24]]:
		var v := SliceVines.new()
		v.tangle(Vector3.ZERO, Vector3.FORWARD, Vector3.RIGHT, 31 + _vines.size())
		v.top_level = true
		v.set_meta("dressed", true)
		add_child(v)
		_vines.append([v, q[0], q[1]])
	_anchor = SliceVines.new()
	_anchor.tangle(Vector3.ZERO, Vector3.FORWARD, Vector3.RIGHT, 77)
	_anchor.top_level = true
	_anchor.set_meta("dressed", true)
	_anchor.visible = false
	add_child(_anchor)


func asks() -> String:
	return plan.stages[stage].get("asks", "print")


func _gift_at(what: String, at_: Vector3, dir: Vector3, r: float) -> void:
	super(what, at_, dir, r)
	if what != "varuna" or dead:
		return
	_soft.append({"at": at_, "t": float(plan.get("ring_stays", 20.0) if asks() == "ring" else plan.get("soft", 9.0)), "r": r})
	if asks() == "roots" and _flat_far(at_, position) < r + radius + 1.6:
		_grow(0.9)


## Which pieces of the ring round him are soft: counted from where he stands now, so a ring he has walked out of is none.
func _count_ring() -> void:
	_wet.fill(0.0)
	for q in _soft:
		var out: Vector3 = (q.at - position) * Vector3(1, 0, 1)
		if out.length() < 1.0 or out.length() > 13.0:
			continue
		var half := maxf(TAU / BINS * 0.55, atan2(float(q.r) * 0.8, out.length()))
		for i in BINS:
			if absf(angle_difference(TAU * (i + 0.5) / BINS, atan2(out.x, out.z))) < half:
				_wet[i] = maxf(_wet[i], q.t)
	var bed: Array = level.extras.filter(func(x): return x.has_method("soft_at"))
	var free := BINS / 2 # rain has to do the other half
	for i in BINS:
		var a := TAU * (i + 0.5) / BINS
		if free > 0 and _wet[i] <= 0.0 and bed.any(func(x): return x.soft_at(position + Vector3(sin(a), 0, cos(a)) * 5.0)):
			_wet[i] = 0.1
			free -= 1


func _grow(secs: float) -> void:
	var i := 0 if _root[0] < 1.0 else 1
	if _root[i] >= 1.0:
		return
	_root[i] = minf(1.0, _root[i] + secs / float(plan.get("needs", 3.0)))
	if _root[i] >= 1.0:
		level.audio.play_at("ward", position + Vector3(0, tall() * 0.4, 0), 0.0, 0.8)
		if i == 0:
			_once("one_root", "The roots on his arm are alive. Keep the rain over him")


func _every_frame(dt: float) -> void:
	super(dt)
	if dead or state in ["dormant", "emerge"]:
		return
	level.plan.boss.goal = GOALS[asks()]
	for q in _soft:
		q.t -= dt
	_soft = _soft.filter(func(q): return q.t > 0.0)
	if asks() == "ring":
		_count_ring()
		if _wet.count(0.0) == BINS / 2:
			_once("half", "Half the ring is soft. Go on round him")
	var rain: Vector3 = level.gifts.rain_at() if level.gifts is SlicePowers else Vector3.INF
	if rain != Vector3.INF:
		if asks() == "roots" and not rider and state != "rest" and _flat_far(rain, position) < 3.0 + radius + 1.6:
			_grow(dt)
	_show_roots()
	_tell_again(dt)
	if level.guide:
		level.guide.steps(LISTS[asks()], 1 if rider or state in ["stunned", "held", "rest", "ridden"] or asks() == "print" and not _soft.is_empty() else 0)
	if rider or state in ["turn", "stunned", "held", "rest", "ridden"]:
		return
	if asks() == "roots" and _root[0] >= 1.0 and _root[1] >= 1.0:
		if hold_arm(float(plan.get("held", 9.0))):
			_root = [0.45, 0.45] # if he tears loose, they need less rain the next time
			_anchor.global_position = target_pos + Vector3(0, -0.2, 0)
			_anchor.visible = true
			_tell("roots", "Roots hold his arm. Climb him!")
	elif asks() == "ring" and _wet.count(0.0) <= BINS - CLOSED:
		if sink_in("chest", float(plan.get("held", 9.0)) + 2.0):
			_soft.clear()
			SliceLife.of(level).wake(position, 9.0)
			_tell("chest", "The ground swallows him. Climb to his throat!")


## Seconds without an answer: he says once more, plainer, what Angada could see for himself.
func _tell_again(dt: float) -> void:
	if state in ["rest", "ridden", "turn"]:
		_hint = 0.0
		return
	_hint += dt
	if _hint > (9.0 if _hints == 0 else 38.0):
		_hint = 0.0
		_hints += 1
		level.hud.toast({"print": "He treads where Angada stands. Let it rain there ([s_gift], then hold [s_attack]) and step aside",
			"roots": "Dead roots still hang on his arm and his side. [s_gift], then hold [s_attack]: keep the rain over him",
			"ring": "Lure him into the water of his own bed. Then lead the rain in a ring round him: hold [s_attack] and run"}[asks()])


func _show_roots() -> void:
	for i in 2:
		var v: SliceVines = _vines[i][0]
		var b := skel.find_bone(_vines[i][1])
		var xf := skel.global_transform * skel.get_bone_global_pose(b)
		var s: float = float(_vines[i][2]) * tall() / 5.0
		v.visible = visible and _hole < tall() * 0.3
		v.global_transform = Transform3D((Basis(Vector3.RIGHT, 0.0) * xf.basis.orthonormalized()) * s, xf.origin - xf.basis.orthonormalized().y * 0.55 * s)
		v.show_life(_root[i] if asks() == "roots" or state == "rest" else 0.0, 0.0, 0.0)
	if _anchor.visible:
		_anchor.global_transform.basis = Basis(Vector3.UP, 0.4) * 1.25
		_anchor.show_life(1.0, 0.0, 0.0)
		if state != "rest" and not rider:
			_anchor.visible = false


# ------------------------------------------------------------------ 1: his own footprint
func _next_foot(w: float) -> void:
	super(w)
	if asks() != "print":
		return
	_once("steps", "He treads where Angada stands")


func _trod(at_: Vector3) -> void:
	if asks() == "roots" or not _soft.any(func(q): return _flat_far(q.at, at_) < float(q.r) + 0.9):
		return
	if asks() == "ring": # not enough to hold him, but he has to pull his foot free, and stays where he is
		_steps = 0
		_over(1.3)
		SliceFx.splash(level, at_ + Vector3(0, 0.2, 0), 2.0)
		return
	if sink_in("knee", float(plan.get("stuck", 5.0))):
		_soft.clear()
		_once("knee", "He has sunk in! Strike his hand")
		SliceFx.splash(level, at_ + Vector3(0, 0.2, 0), 3.0)


## Without his hand on the ground nothing reaches him; where he has laid it down himself (palm) blows count a little.
func _hand_struck(from: Vector3) -> bool:
	return asks() == "print" and state == "rest" and _flat_far(from, target_pos) < 4.2


func _share(from: Vector3, power: float, effect: String, wear: float) -> float:
	return super(from, power, effect, wear) * (1.0 if _held else 0.4)


func _may_climb(h: SliceHero) -> bool:
	return asks() != "print" and _held and state == "rest" and super(h)


# ------------------------------------------------------------------ the end
func _turn_stage() -> void:
	super()
	_hint = 0.0
	_hints = 0
	_root = [0.0, 0.0]
	_soft.clear()
	_in_hole = false


## No kneeling: one blow with the open hand, and he falls.
func _to_his_knees() -> void:
	hp = 0.0
	_in_hole = false
	level.slow_motion(0.8, 0.3)
	level.audio.play_at("roar", position, 3.0, 0.55)
	die((position - level.hero.position) * Vector3(1, 0, 1))
	get_tree().create_timer(1.1, false).timeout.connect(func() -> void:
		level.kick(1.2)
		level.audio.play_at("slam", position, 4.0, 0.5)
		for i in 7:
			var out := Vector3.BACK.rotated(Vector3.UP, facing + PI) * tall() * 0.13 * i
			SliceFx.burst(level, position + out + Vector3(randf_range(-2, 2), 0.3, randf_range(-2, 2)), "dust", Vector3.UP, 3.0))
