class_name SliceGaze
extends Node
## The player's own small turn of the picture (Reddy, 30 Dec: "give camera control to the player"): the right stick to
## the left or right, or the mouse moved with its middle button held, turns the camera up to MOST degrees round Angada.
## It goes gently and drifts back when he lets go. Not while a god's power is aimed, a foe is marked, a fight is on (the
## stick aims his blows then), in a side view (it would spoil what a stage shows), in a scene, or with the setting
## "Turn the camera with the right stick" off (SliceGaze.on). The keys go with it: views.right() and ahead() add `turn`.

const MOST := 30.0 ## degrees to each side
const PACE := 70.0 ## degrees a second at its fastest
const BACK := 22.0 ## degrees a second on the way back
const REST := 0.5 ## seconds after he lets go before it drifts back
const DRAG := 0.12 ## degrees for each point the mouse moves

static var on := true ## the player's wish (settings, Comfort)

var lv: SliceLevel
var turn := 0.0 ## radians, as views.turn counts
var _want := 0.0 ## degrees
var _vel := 0.0
var _idle := 9.0
var _mouse := 0.0
var _held := false


func setup(level: SliceLevel) -> void:
	lv = level


## May he turn the picture just now?
func may() -> bool:
	if not on or lv.mode != "play" or not lv.hero.input_enabled or lv.wheel_open or lv.in_scene() or lv.arena.up():
		return false
	if lv.views.on_line() or lv.mark.on() or Input.is_action_pressed("s_gift") or (lv.gifts.pad and lv.gifts.pad.on):
		return false
	return not lv._in_a_fight()


## Is the stick's left and right the picture's just now (eye.gd: then it does not push the picture sideways as well)?
func takes() -> bool:
	return may() and lv.using_pad


func _mouse_free() -> bool: # a player may have given the middle button to a move
	for a in InputMap.get_actions():
		if String(a).begins_with("s_"):
			for e in InputMap.action_get_events(a):
				if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_MIDDLE:
					return false
	return true


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_MIDDLE:
		_held = ev.pressed and may() and _mouse_free()
	elif ev is InputEventMouseMotion and _held:
		_mouse = clampf(_mouse - ev.relative.x * DRAG, -MOST, MOST)


func lean(cam: Camera3D, dt: float) -> void:
	var ok := may()
	var stick := Input.get_axis("s_aim_left", "s_aim_right") if ok and lv.using_pad else 0.0
	stick = signf(stick) * smoothstep(0.25, 0.95, absf(stick))
	if not ok:
		_held = false
	var asked := absf(stick) > 0.0 or _held
	_idle = 0.0 if asked else _idle + dt
	if absf(stick) > 0.0:
		_want = -stick * MOST
		_mouse = _want
	elif _held:
		_want = _mouse
	elif _idle > REST or not ok:
		_want = move_toward(_want, 0.0, (BACK if ok else PACE) * dt)
		_mouse = _want
	# eased at both ends: it neither starts nor stops with a jerk
	var now := rad_to_deg(turn)
	var gap := _want - now
	var speed := clampf(gap * 4.0, -PACE, PACE)
	_vel = move_toward(_vel, speed, 260.0 * dt)
	if absf(gap) < 0.15 and absf(_vel) < 2.0: # too little to be seen
		now = _want
		_vel = 0.0
	else:
		now = clampf(now + _vel * dt, -MOST, MOST)
	turn = deg_to_rad(now)
	if absf(turn) < 0.0001:
		return
	var pivot: Vector3 = lv.hero.global_position
	var rot := Basis(Vector3.UP, turn)
	var t := cam.global_transform
	var at := pivot + rot * (t.origin - pivot)
	for o in [Vector2.ZERO, Vector2(1, 1), Vector2(-1, -1)]: # never inside a hill
		at.y = maxf(at.y, lv.height_at(at.x + o.x, at.z + o.y) + 1.2)
	cam.global_transform = Transform3D(rot * t.basis, at)
