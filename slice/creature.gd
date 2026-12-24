class_name SliceCreature
extends Node3D
## An animal, bird or sea beast with a real skeleton. How to use one:
##   var h := SliceCreature.make("horse")   # its front looks along +z, its feet stand at y = 0
##   add_child(h)
##   h.go(6.0)            # call it whenever its speed changes: picks walk, trot or run, and
##                        # plays it just as fast as the ground goes by, so no foot slides
##   h.play("rear")       # one movement; afterwards it goes back to what it did before
##   h.fly(true)          # birds: flaps a few times, glides, flaps again
## Swimmers lie with their middle at y = 0 and swim all the time.
## Which movements each one has, how long they take and how fast they go stands in
## slice/assets/creatures/creatures.json (written by tools/prepare_models.mjs).
## Pictures of every movement: slice/tests/creature_sheet.gd

signal played(clip: String)

const DIR := "res://slice/assets/creatures/"
## Movements that happen once. All others go round and round.
const ONCE := ["strike", "rear", "jump", "hit", "die", "bite", "claw", "snap", "slam", "jab", "flip", "beaten",
	"rise", "land", "attack", "fall", "alert", "charge", "dive", "howl", "turn", "preen", "look", "dig", "paw", "peck"]
## After these it stays in the last pose.
const STAY := ["die", "fall", "beaten", "flip"]
const WALKS := ["sneak", "walk", "trot", "run", "sprint"]
## What it does when nothing is asked of it, now and then.
const PASTIMES := ["look", "graze", "paw", "preen", "peck", "sniff", "eat", "dig"]
## How many wing beats, and seconds of gliding, between: birds that seldom beat their wings, and busy ones.
const FLIGHT := {
	great_eagle = {beats = [2, 4], glide = [2.5, 6.0], rate = 1.0},
	garuda = {beats = [2, 3], glide = [2.0, 4.0], rate = 0.75},
	crow = {beats = [3, 6], glide = [0.6, 1.8], rate = 1.0},
	parrot = {beats = [8, 14], glide = [0.0, 0.0], rate = 1.5},
	bee = {beats = [1, 1], glide = [0.0, 0.0], rate = 1.0},
}
## Trappings from slice/assets/things, made to fit the first moment of its idle, each tied to one bone.
const WEARS := {war_elephant = {howdah = "Bip01_Spine1", elephant_brow = "Bip01_Head"}}

static var _facts := {}

var anim: AnimationPlayer
var model: Node3D
var kind := ""
var flying := false
var speed := 0.0
## false: it only does what it is told, no looking round by itself
var lively := true
var _once := ""
var _next := 4.0
var _gliding := false
var _wing := 0.0


static func facts(k: String) -> Dictionary:
	if _facts.is_empty():
		_facts = JSON.parse_string(FileAccess.get_file_as_string(DIR + "creatures.json"))
	return _facts.get(k, {})


static func kinds() -> Array:
	facts("")
	return _facts.keys()


static func make(k: String) -> SliceCreature:
	var c := SliceCreature.new()
	c.kind = k
	c.model = (load(DIR + k + ".glb") as PackedScene).instantiate()
	c.add_child(c.model)
	c.anim = c.model.find_children("*", "AnimationPlayer", true, false)[0]
	for n in c.anim.get_animation_list():
		c.anim.get_animation(n).loop_mode = Animation.LOOP_NONE if n in ONCE else Animation.LOOP_LINEAR
	for w: String in WEARS.get(k, {}):
		c._wear(w, WEARS[k][w])
	c.anim.animation_finished.connect(c._done)
	c._next = randf_range(3.0, 9.0)
	return c


func _wear(thing: String, bone_name: String) -> void:
	var sk: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	# find_bone wants the whole name, and the download put numbers behind it
	for i in sk.get_bone_count():
		if not sk.get_bone_name(i).begins_with(bone_name):
			continue
		var tie := BoneAttachment3D.new()
		sk.add_child(tie)
		tie.bone_name = sk.get_bone_name(i)
		var it: Node3D = (load("res://slice/assets/things/%s.glb" % thing) as PackedScene).instantiate()
		tie.add_child(it)
		# where the skeleton stands in the model, and the bone in it at the first moment
		var a := anim.get_animation("idle")
		var pose_now := Transform3D()
		var chain: Array[int] = []
		var b := i
		while b >= 0:
			chain.push_front(b)
			b = sk.get_bone_parent(b)
		for j in chain:
			var t := sk.get_bone_rest(j)
			var pos := t.origin
			var rot := t.basis.get_rotation_quaternion()
			var sca := t.basis.get_scale()
			for n in a.get_track_count():
				if String(a.track_get_path(n)).get_slice(":", 1) != sk.get_bone_name(j):
					continue
				match a.track_get_type(n):
					Animation.TYPE_POSITION_3D: pos = a.position_track_interpolate(n, 0.0)
					Animation.TYPE_ROTATION_3D: rot = a.rotation_track_interpolate(n, 0.0)
					Animation.TYPE_SCALE_3D: sca = a.scale_track_interpolate(n, 0.0)
			pose_now *= Transform3D(Basis(rot).scaled_local(sca), pos)
		var there := Transform3D()
		var up: Node3D = sk
		while up != model:
			there = up.transform * there
			up = up.get_parent()
		it.transform = (there * pose_now).affine_inverse()
		return


static func clips_of(k: String) -> Array:
	return (facts(k).get("clips", {}) as Dictionary).keys()


func has(clip: String) -> bool:
	return anim.has_animation(clip)


func _ready() -> void:
	_settle(0.0)
	# not every one of a herd in step
	if not anim.current_animation.is_empty():
		anim.seek(randf() * anim.current_animation_length, true)


## Metres a second a movement covers by itself.
func natural(clip: String) -> float:
	return float(facts(kind).get("clips", {}).get(clip, {}).get("speed", 0.0))


## Moves its legs for this speed over the ground (metres a second). It does not move it: whoever calls it does.
func go(metres_a_second: float) -> void:
	speed = metres_a_second
	if _once.is_empty():
		_settle(0.25)


## One movement. What it did before goes on afterwards, unless it is one that ends lying down.
func play(clip: String, quick := 1.0) -> void:
	if not has(clip):
		return
	_once = clip
	anim.play(clip, 0.2, quick)


## Back to standing or walking, also after a movement that ends lying down.
func recover() -> void:
	_once = ""
	_settle(0.4)


func fly(on: bool) -> void:
	flying = on
	_gliding = false
	_wing = 0.0
	if _once.is_empty():
		_settle(0.3)


func _done(clip: StringName) -> void:
	if clip == _once:
		played.emit(String(clip))
		if String(clip) not in STAY:
			recover()


func _settle(blend: float) -> void:
	var clip := "idle"
	var rate := 1.0
	if flying and has("fly"):
		clip = "glide" if _gliding else "fly"
		rate = 1.0 if _gliding else FLIGHT.get(kind, {rate = 1.0}).rate
	elif has("swim") and not has("walk"):
		clip = "swim"
		# a slow swimmer beats slowly, a fast one faster, never frantic
		rate = clampf(0.7 + speed * 0.12, 0.7, 1.8)
	elif absf(speed) > 0.05:
		var best := INF
		for w: String in WALKS:
			var n := natural(w)
			if n > 0.0 and absf(log(absf(speed) / n)) < best:
				best = absf(log(absf(speed) / n))
				clip = w
				rate = speed / n
	if not has(clip): # the crab never just stands: it feeds
		clip = "eat" if has("eat") else "swim" if has("swim") else String(anim.get_animation_list()[0])
	if anim.current_animation == clip:
		anim.speed_scale = rate
		return
	# the team's standing pose is built on other bone turns than its gallop: halfway between them it falls apart
	anim.play(clip, 0.0 if kind == "horse_chariot" else blend)
	anim.speed_scale = rate


func _process(delta: float) -> void:
	if flying and _once.is_empty():
		_wing -= delta
		if _wing <= 0.0:
			var f: Dictionary = FLIGHT.get(kind, FLIGHT.crow)
			_gliding = not _gliding and has("glide") and f.glide[1] > 0.0
			var beat: float = facts(kind).get("clips", {}).get("fly", {}).get("seconds", 1.0) / f.rate
			_wing = randf_range(f.glide[0], f.glide[1]) if _gliding else randi_range(f.beats[0], f.beats[1]) * beat
			_settle(0.35)
	elif lively and absf(speed) < 0.05 and _once.is_empty() and not flying:
		_next -= delta
		if _next <= 0.0:
			_next = randf_range(5.0, 14.0)
			var can := PASTIMES.filter(has)
			if not can.is_empty():
				_once = can.pick_random()
				if anim.get_animation(_once).loop_mode == Animation.LOOP_NONE:
					anim.play(_once, 0.4)
				else:
					# a movement that goes round is done twice at most, then left
					var clip := _once
					anim.play(clip, 0.4)
					var t := get_tree().create_timer(anim.get_animation(clip).length)
					t.timeout.connect(func() -> void:
						if _once == clip:
							recover())


## Holds one moment of a movement (0 to 1), for pictures.
func pose(clip: String, k: float) -> void:
	set_process(false)
	_once = clip
	anim.speed_scale = 1.0
	anim.play(clip)
	anim.seek(anim.get_animation(clip).length * k, true)
	anim.pause()
