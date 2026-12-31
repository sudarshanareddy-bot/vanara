class_name SliceFace
extends Node
## Lets a face live: it blinks, the mouth moves with the words, the brows with the mood. For every
## model that brings the shapes "blink", "open" and "brows" (0..1); the others simply have none.
##   SliceFace.of(skel).say("a line")       his mouth speaks it, as long as it takes to say it
##   SliceFace.of(skel).mood = 0.6          brows: 0 at rest, 1 as far as they go

var mood := 0.0
var shut := false ## he sleeps
var _lids := 0.0
var _mesh: MeshInstance3D
var _at := {} ## shape: its number
var _t := 0.0
var _next := 1.0 ## when he blinks again
var _said: PackedFloat32Array = [] ## how wide the mouth stands, for every beat of the line
var _spoke := 0.0
var _open := 0.0
var _brow := 0.0
var _lift := 0.0

const BEAT := 0.085 ## seconds for a letter group


static func of(skel: Skeleton3D) -> SliceFace:
	return skel.get_node_or_null("Face") as SliceFace if skel else null


static func give(skel: Skeleton3D, body: MeshInstance3D) -> void:
	var at := {}
	for i in body.mesh.get_blend_shape_count() if body.mesh is ArrayMesh else 0:
		at[String(body.mesh.get_blend_shape_name(i))] = i
	if at.is_empty():
		return
	var f := SliceFace.new()
	f.name = "Face"
	f._mesh = body
	f._at = at
	f._next = randf_range(0.4, 3.0)
	skel.add_child(f)


## The mouth opens on the vowels, shuts on m, b, p and between sentences.
func say(what: String) -> void:
	_said.clear()
	_spoke = 0.0
	var was := ""
	for c in what.to_lower():
		if c in "aeiouy":
			if was in "aeiouy" and was != "":
				continue
			_said.append({"a": 0.85, "o": 0.75, "e": 0.55, "i": 0.42, "u": 0.45, "y": 0.35}[c] * randf_range(0.8, 1.1))
			_said.append(0.28)
		elif c in "mbp":
			_said.append(0.0)
		elif c == ",":
			_said.append_array([0.05, 0.0, 0.0])
		elif c in ".?!":
			_said.append_array([0.0, 0.0, 0.0, 0.0, 0.0])
		was = c


func hush() -> void:
	_said.clear()


func speaking() -> bool:
	return _spoke < _said.size() * BEAT


func _process(dt: float) -> void:
	_t += dt
	var down := 0.0
	if _t > _next: # down fast, up a little slower
		var u := _t - _next
		down = smoothstep(0.0, 0.07, u) * (1.0 - smoothstep(0.10, 0.22, u))
		if u > 0.24:
			_next = _t + (0.18 if randf() < 0.15 else randf_range(1.8, 5.5))
	var wide := 0.0
	if speaking():
		var k := _spoke / BEAT
		var i := int(k)
		wide = 0.6 * lerpf(_said[mini(i, _said.size() - 1)], _said[i + 1] if i + 1 < _said.size() else 0.0, k - i)
		_lift = move_toward(_lift, 0.35 if wide > 0.38 else 0.0, dt * 1.5) # the brows go with the strong words
		_spoke += dt
	else:
		_lift = move_toward(_lift, 0.0, dt)
	_open = lerpf(_open, wide, 1.0 - exp(-dt * 26.0))
	_brow = move_toward(_brow, clampf(mood + _lift, 0.0, 1.0), dt * 2.5)
	_lids = move_toward(_lids, 1.0 if shut else 0.0, dt * 1.6)
	_shape("blink", maxf(down, _lids))
	_shape("open", _open)
	_shape("brows", _brow)


func _shape(shape: String, k: float) -> void:
	if _at.has(shape) and absf(_mesh.get_blend_shape_value(_at[shape]) - k) > 0.002:
		_mesh.set_blend_shape_value(_at[shape], k)
