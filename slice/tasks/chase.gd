class_name SliceChase
extends SliceTask
## The task "chase": somebody runs, and must be brought down before he is away.
## He waits at `at` until Angada comes near, then flees along `path`. He tires:
## Angada (5.6 m/s) gains on him, and he slows for whoever falls far behind. Each
## blow that lands makes him stumble; `blows` of them end it. If he gets away
## he can be found again where the chase began.
## A path point with a third number lies on a roof: 1, he leaps there from the
## point before; 2, he runs on along the same roof. Blown off it, he springs up again.
## bird: he has taken the shape of a green bird. He flies out of reach from the ground,
## so Angada leaps at him, and now and then he swoops low. A blow makes him tumble,
## then he shoots up again: no two blows of one combo count.
## "rests": [numbers of path points]: there he stops, out of breath, "rest" seconds, and looks round on the ground only. Whoever
## sits in a tree over him can drop on him (one drop ends it); on foot he hears him 9 m off and runs on. He never gets
## away then: his path is a round, and he begins it again.
## ambush: [[number of the path point, kind, x, z], ...]: those who bar the way.

var runner: SliceDemon
var _on := false
var _leg := 0
var _back := 0.0 ## until he is seen again
var _sprung: Array = []
var _bird: SliceVanara
var _air := 0.0 ## his way through the air: up, and now and then down
var _seen := 0 ## blows that counted
var _smart := 0.0 ## a blow still smarts: he is quick and high
var _wait := 0.0 ## he has stood at a roof's edge this long, looking back
var _spring := 0.0 ## until he can leap again
var _helpers: Array = []
var _rest := 0.0 ## he still stands and gets his breath back


func first() -> Dictionary:
	return {"goal": "Catch the runner", "kind": "scout", "at": [0, 0], "path": [], "pace": 4.9, "blows": 3, "ambush": [], "bird": false, "rests": [], "rest": 6.0,
		"says": "", "who": "Rakshasa scout", "away": "He got away. Look for him where you first saw him"}


func start() -> void:
	super()
	if not done and not waits(): # until then nobody is seen of him
		_stand()


func _stand() -> void:
	runner = lv._spawn(SlicePlan.rakshasa(d.kind), _at(d.at), id, false)
	runner.stand_guard()
	runner.beat = []
	if d.bird:
		_feathers()
	if not d.rests.is_empty(): # he still carries his torch: a light that can be followed through the leaves
		lv.treewatch.lookout(runner)
		runner.lookout = false
	_on = false
	_leg = 0
	_sprung.clear()


func _feathers() -> void:
	for m in runner.meshes:
		m.visible = false
	for m in SliceActor._all(runner, "MeshInstance3D"):
		m.visible = false
	runner.aloft = 1.2
	var b := SliceVanara.new()
	_bird = b
	runner.add_child(b)
	b.setup("parrot")
	b.position.y = 0.6
	b.play_clip("flap")


func goals() -> Array:
	if done or waits():
		return []
	if is_instance_valid(runner) and not runner.dead:
		return [runner.position]
	return [] if entered or _on else [_at(d.at)] # caught: no sign leaps back to where he first stood


func tick(dt: float) -> bool:
	if done or waits():
		return false
	if runner == null:
		_stand()
	var h := lv.hero
	if _back > 0.0:
		_back -= dt
		if _back <= 0.0:
			_stand()
		return true
	if not is_instance_valid(runner) or runner.dead:
		if _on or entered:
			entered = true
			_send_away(_helpers)
			_finish()
		return false
	var far := runner.position.distance_to(h.position)
	if not _on:
		if far < 9.0 or not runner.unaware() and far < 16.0:
			_flee()
		elif far > 26.0 and not d.main:
			return false
		lv.hud.objective(d.goal)
		return true
	for a in d.ambush:
		if _leg >= int(a[0]) and not a in _sprung:
			_sprung.append(a)
			_helpers.append_array(_send_wave([a.slice(1)]))
	# he looks back: fair to the slow, exciting for the quick
	runner.speed = d.pace * clampf(remap(far, 5.0, 16.0, 1.03, 0.72), 0.72, 1.03)
	var to: Vector3 = runner.flee_to - runner.position
	_spring -= dt
	runner.flee_straight = _roof(_leg) == 2
	if _rest > 0.0:
		_resting(dt, far)
		return true
	if runner.state == "leap":
		return true
	if Vector2(to.x, to.z).length() < 1.1 and (d.bird or absf(to.y) < 1.5):
		# before each leap he looks back: whoever follows does not lose him from sight
		runner.looks_back = _wait < 7.0 and far > 9.0 and _leg + 1 < d.path.size() and (_roof(_leg) > 0 or _roof(_leg + 1) == 1)
		if runner.looks_back:
			_wait += dt
			return true
		_wait = 0.0
		if d.rests.any(func(q): return int(q) == _leg):
			_rest = float(d.rest)
			runner.stop_action()
			runner.home = runner.position
			runner.stand_guard()
			runner.beat = []
			runner.strolls = false
			_look = runner.facing
		_leg += 1
		if _leg >= d.path.size() and not d.rests.is_empty():
			_leg = 0
		if _rest > 0.0:
			return true
		if _leg >= d.path.size():
			_escape()
			return true
		runner.flee_to = _spot(_leg)
		if _roof(_leg) == 1 or _roof(_leg) == 0 and _roof(_leg - 1) > 0:
			_leap()
			return true
	if runner.state in ["chase", "guard", "return", "search", "suspect"]: # back on his feet
		runner._set_state("flee")
	if d.bird:
		_fly(dt)
	elif d.path.any(func(p): return p.size() > 2):
		_count(dt)
		if _smart > 0.0:
			runner.speed = d.pace * 1.35
		elif not d.path.slice(_leg).any(func(p): return p.size() > 2): # the roofs are behind him, and he is out of breath
			runner.speed *= 0.84
	if not d.bird and runner.state == "flee" and _spring <= 0.0 and absf(runner.flee_to.y - runner.position.y) > 1.5 and (_roof(_leg) > 0 or runner.position.y > lv.height_at(runner.position.x, runner.position.z) + 1.5):
		_leap()
	runner.hp = runner.max_hp * maxf(1.0 - float(runner.hits_taken) / float(d.blows), 0.02) # the bar over him counts the blows
	if runner.hits_taken >= int(d.blows):
		runner.die((runner.position - h.position).normalized())
	lv.hud.objective(d.goal) # how far he is stands beside it already
	return true


var _look := 0.0

## Bent over his knees, he looks left and right, never up.
func _resting(dt: float, far: float) -> void:
	var h := lv.hero
	if not h.takedown.is_empty() and h.takedown.d == runner:
		return
	_rest -= dt
	runner.aware = 0.0
	runner.facing = _look + sin(_rest * 1.3) * 0.7
	var on_foot: bool = not h.in_crown() and h.position.y < runner.position.y + 2.5
	if _rest <= 0.0 or on_foot and far < 9.0 or not runner.unaware():
		_rest = 0.0
		runner.flee_to = _spot(_leg)
		runner._set_state("flee")


func _flee() -> void:
	lv.hud.untoast(d.away)
	if not entered:
		_enter()
	_on = true
	_leg = 0
	runner.hits_taken = 0
	_air = 0.0
	_seen = 0
	_smart = 0.0 if d.bird else 2.2 # he has a start on Angada
	runner.quarry = true
	runner.looks_back = false
	_wait = 0.0
	runner.max_hp = 9999.0 # only the number of blows counts
	runner.hp = 9999.0
	runner.flee_to = _spot(0)
	runner.stop_action()
	runner._set_state("flee")
	lv.audio.play_at("spotted", runner.position + Vector3(0, 1.5, 0), 0.0)
	if d.says != "":
		lv.hud.say(d.who, d.says, 3.0, runner)


## One blow at a time: after it he tears himself loose and is quicker for a while.
func _count(dt: float) -> bool:
	_smart = maxf(0.0, _smart - dt)
	var fresh := runner.hits_taken > _seen and _smart <= 0.0
	if fresh:
		_seen += 1
		_smart = 1.7
	runner.hits_taken = _seen
	return fresh


const HIGH := 3.1
const SWOOP := 4.6 ## seconds from one swoop to the next

func _fly(dt: float) -> void:
	_air += dt
	if _count(dt):
		_air = 0.0
		SliceFx.burst(lv, runner.position + Vector3(0, 0.6, 0), "leaves", Vector3.UP, 0.8) # green feathers
	if _smart < 1.3 and runner.state != "flee": # he tumbles, he does not lie there like a man
		runner.stop_action()
		runner._set_state("flee")
	var low := _smart <= 0.0 and fmod(_air, SWOOP) > SWOOP - 1.3
	runner.aloft = 0.7 if low else HIGH + 0.25 * sin(_air * 2.1)
	runner.speed = d.pace * 1.25 if _smart > 0.0 else runner.speed * (0.5 if low else 0.86) # he hangs in the wind to count the ranks
	if is_instance_valid(_bird):
		var rises := runner.position.y < lv.height_at(runner.position.x, runner.position.z) + runner.aloft - 0.3
		_bird.play_clip("fly" if low else "flap", 0.2, 1.5 if rises else 1.0)


func _roof(i: int) -> int:
	return int(d.path[i][2]) if d.path[i].size() > 2 else 0


func _spot(i: int) -> Vector3:
	var p := _at(d.path[i])
	if _roof(i) > 0:
		p.y = lv.world.floor_at(p + Vector3(0, 40, 0), 0.0, false).y
	return p


func _leap() -> void:
	_spring = 2.5 # whoever knocked him off a roof has that long to strike again
	runner._start_leap(runner.flee_to)


func _escape() -> void:
	SliceFx.burst(lv, runner.position + Vector3(0, 1, 0), "leaves", Vector3.UP, 1.6)
	lv.rustle(runner.position + Vector3(0, 3, 0), 1.4)
	_send_away([runner])
	_send_away(_helpers)
	_helpers.clear()
	_on = false
	_back = 4.0
	lv.hud.toast(d.away)


func reset() -> void:
	super()
	_send_away(_helpers)
	_helpers.clear()
	if not done:
		if is_instance_valid(runner):
			_send_away([runner])
		_back = 0.0
		if not waits():
			_stand()


func recall(s: Dictionary) -> void:
	super(s)
	if done and is_instance_valid(runner):
		_send_away([runner])


func at_once() -> int:
	return 2


func shout() -> float:
	return 0.0
