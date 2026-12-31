class_name SliceLastWalk
extends SliceExtra
## What stays of the giant and of the blow that hit Laghu (The Sleeping Asura): the rock Laghu hides behind, the dead
## giant and the mace where they fell, and the long way back with the boy in his arms. Between the steps `after` and
## `before` Angada only walks (hero.bears); `lines`: [[metres he has gone, who, words, seconds], ...].

const PACE := 0.32

var _rock: Node3D
var _behind: SliceVanara ## Laghu at the rock,
var _borne: SliceVanara ## and in his arms
var _giant: SliceVanara
var _mace: Node3D
var _gone := 0.0
var _last := Vector3.INF
var _said := 0
var _on := false
var _rule := {}


func first() -> Dictionary:
	return {"rock": [0, 0, 0], "giant": [0, 0, 0], "size": 7.3, "mace": [0, 0, 0], "hides": "tracks", "after": "one_blow", "before": "give_him", "lines": [], "tree": []}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.rock[0], z - d.rock[1]).length() < 3.0


func _at(q: Array) -> Vector3:
	return Vector3(q[0], lv.world.floor_at(Vector3(q[0], 60.0, q[1]), 0.0, false).y, q[1])


func begin() -> void:
	_rock = SliceStageThings.make("hiding_rock")
	lv.add_child(_rock)
	_rock.position = Vector3(d.rock[0], lv.height_at(d.rock[0], d.rock[1]) - 0.08, d.rock[1])
	_rock.rotation.y = deg_to_rad(d.rock[2])
	lv.world.add_box(Vector2(d.rock[0], d.rock[1]), Vector2(1.9, 0.6), deg_to_rad(d.rock[2]), _rock.position.y - 0.5, _rock.position.y + 1.2)
	if not d.tree.is_empty() and lv.devotion.did("help", "shoot"): # the green shoot they once gave water to has become a small tree
		_small_tree(Vector3(d.tree[0], lv.height_at(d.tree[0], d.tree[1]), d.tree[1]))


func _somebody(id: String, who: String, look: String) -> SliceVanara:
	var v := SliceVanara.new()
	lv.add_child(v)
	v.set_meta("who", who)
	v.setup(look, Color.WHITE)
	v.near(true)
	v.name = id
	return v


func _done(step: String) -> bool:
	return lv.story.holds(["done:" + step])


func tick(_dt: float) -> void:
	var hides: bool = _done(d.hides) and not _done(d.after)
	if hides and _behind == null:
		_behind = _somebody("LaghuHides", "laghu", "chapala")
		var back := Vector3(0, 0, -0.95).rotated(Vector3.UP, deg_to_rad(d.rock[2]))
		_behind.position = _at([d.rock[0] + back.x, d.rock[1] + back.z])
		_behind.rotation.y = deg_to_rad(d.rock[2])
		_behind.play_clip("Low", 0.0)
	elif not hides and _behind:
		_behind.queue_free()
		_behind = null
	if _done(d.after) and _giant == null:
		_leave()
	var carries: bool = _done(d.after) and not _done(d.before) and not lv.in_scene()
	if carries != _on:
		_take(carries)
	if _on:
		_walk()


## The dead giant and the mace, where the scene showed them.
func _leave() -> void:
	_giant = _somebody("Fallen", "r_asura", "runner")
	_giant.scale = Vector3.ONE * float(d.size)
	_giant.position = _at(d.giant)
	_giant.rotation = Vector3(-1.45, deg_to_rad(d.giant[2]), 0)
	_giant.play_clip("Idle", 0.0)
	_giant.anim.seek(0.0, true)
	_giant.anim.speed_scale = 0.0
	_giant.process_mode = Node.PROCESS_MODE_DISABLED
	var mid := Vector2(0, -6.4).rotated(-deg_to_rad(d.giant[2])) # he lies on his back, his head behind his feet
	lv.world.add_box(Vector2(d.giant[0], d.giant[1]) + mid, Vector2(2.6, 6.8), deg_to_rad(d.giant[2]), -2.0, 2.6)
	_mace = SliceStageThings.make("his_mace")
	lv.add_child(_mace)
	_mace.position = _at(d.mace)
	_mace.rotation.y = deg_to_rad(d.mace[2])


func _take(yes: bool) -> void:
	_on = yes
	var h := lv.hero
	h.mover.careful = yes
	h.mover.laden = yes
	if yes:
		h.crouching = false
		h.stop_action()
		h.bears = self
		_rule = SlicePlan.filled({"off": ["jump", "double", "climb", "trees", "dash", "strike", "power"], "why": "He carries Laghu"}, SliceLimits.FIRST)
		lv.limits._rules.append(_rule)
		_borne = _somebody("Borne", "laghu", "chapala")
		_borne.play_clip("Idle", 0.0)
		_last = lv.hero.position
	else:
		h.bears = null
		lv.limits._rules.erase(_rule)
		if _borne:
			_borne.queue_free()
			_borne = null


## No weapon and no word of advice about blows on this way.
func solemn() -> bool:
	return true


## How fast he goes with the boy: a walk, never a run.
func pace() -> float:
	return PACE


func _walk() -> void:
	var h := lv.hero
	var step := (h.position - _last) * Vector3(1, 0, 1)
	_last = h.position
	if step.length() < 1.0:
		_gone += step.length()
	if _said < d.lines.size() and _gone > float(d.lines[_said][0]):
		var l: Array = d.lines[_said]
		_said += 1
		lv.hud.say(l[1], l[2], l[3])


## Across his arms, his head at the left elbow: as in a scene ("in_arms", theatre/scene.gd).
func _process(_dt: float) -> void:
	if not _on or _borne == null or lv.hero.skel == null:
		return
	var h := lv.hero
	var sk := h.skel
	var hand := func(b: String) -> Vector3: return (sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b))).origin
	var up := sk.global_basis.y.length()
	var b := Basis(Vector3.UP, h.global_rotation.y)
	var mid: Vector3 = (hand.call("DEF-hand.L") + hand.call("DEF-hand.R")) * 0.5
	var long: float = _borne.skel.get_bone_global_rest(_borne.skel.find_bone("DEF-hips")).origin.y * _borne.skel.global_basis.y.length()
	_borne.global_transform = Transform3D((b * Basis(Vector3.UP, -PI / 2) * Basis(Vector3.RIGHT, -PI / 2)).scaled(_borne.scale), mid + b * Vector3(-long - 0.12 * up, 0.10 * up, -0.04 * up))


func _small_tree(p: Vector3) -> void:
	var n := SliceStageThings.make("small_tree")
	lv.add_child(n)
	n.position = p
	SliceLife.of(lv).wake(p, 2.6)


func memory() -> Dictionary:
	return {"gone": _gone, "said": _said}


func recall(m: Dictionary) -> void:
	_gone = m.get("gone", 0.0)
	_said = m.get("said", 0)
