class_name SliceViews
extends Node
## Camera areas ("views" in a level's file): while Angada is inside one, the picture is the one chosen for it: from the
## side and still, with him kept on one line (2D); from above, like a map; or low behind him. The keys follow the
## picture. Level.gd asks lean() every frame, and right() and ahead() for what the keys mean.
## {"at": [x, z], "half": [half as wide, half as deep, both as the picture shows them], "yaw": degrees the camera looks,
##  "look", "shows": metres across the picture (0: all of the area), "tilt": degrees down, "high": metres above the
##  ground of the middle of the picture, "secs": how long the change takes, "line": he keeps to one line, "follow", "cut",
##  "over": true: it takes him even while a wider area around it holds him (a puzzle in a level that looks one way)}

## The look "stage" is the one for 2D stretches: close, he and his enemies on one line, no way in or out but its two ends,
## nothing grows between it and the camera, and the picture goes along inside it ("tall": how high he may get in it).

const FOV := 30.0
const WIDE := 0.9527 ## metres across the picture for each metre of distance, at FOV and 16 : 9
const FIRST := {"at": [0, 0], "half": [15.0, 5.0], "yaw": 45.0, "look": "side", "shows": 0.0, "tilt": 8.0, "high": 5.0, "secs": 1.2, "line": true, "follow": false, "cut": true, "when": [], "climb": false} ## when: facts (story.gd) that must hold
const LOOKS := {
	"side": {"says": "From the side, 2D", "tilt": 8.0, "high": 5.0, "line": true, "follow": false, "cut": true, "shows": 0.0},
	"stage": {"says": "From the side, close, like a stage", "tilt": 9.0, "high": 2.6, "line": true, "follow": true, "cut": false, "shows": 20.0, "tall": 8.0, "ends": 3.0},
	"wall": {"says": "Square to a wall, up it with him", "tilt": 10.0, "high": 2.0, "line": false, "follow": true, "cut": false, "shows": 18.0, "climb": true},
	"above": {"says": "From above, like a map", "tilt": 76.0, "high": 0.0, "line": false, "follow": false, "cut": true, "shows": 0.0},
	"behind": {"says": "Low behind him", "tilt": 18.0, "high": 2.0, "line": false, "follow": true, "cut": false, "shows": 16.0},
}
const EDGE := 1.0 ## so far past its edge an area still holds him,
const DEEP := 1.5 ## and so far inside he must be before it takes him: on the border itself nothing changes
const SURE := 4.0 ## seconds a change stands before the opposite one may follow, unless he is well past (WELL)
const WELL := 3.0
const ROOF := 5.0 ## what is higher than this above the ground is cut away in a picture from above

const ROOM := 3.0 ## metres of picture beyond the area, above and below: he is seen whole at its edge
const USUAL := 15.0 ## so far away the usual camera stands: haze is meant for that distance
## A calm camera (docs/MAKING-LEVELS.md): a change of picture takes as long as its size asks for, eased at both ends.
const TURN := 28.0 ## degrees a second it turns on average (half as much again at its fastest),
const TILT := 20.0 ## tilts,
const ZOOM := 0.45 ## and comes nearer or goes back (as a logarithm: 0.69 is twice as near)
const BIG := 100.0 ## a turn of more degrees is not flown with "Calm camera" on: the picture closes and opens again
const KEEP := 0.8 ## of half the picture: no farther from its middle he ever is in an area, nor while it flies
const DIP := 0.22 ## seconds it takes to close

static var calm := true ## the player's wish (settings, Comfort): slower flights, no shake, no leaning in

var lv: SliceLevel
var air := 1.0 ## share of the haze that is left (mood.gd): from far away one would see little else
var list: Array = []
var now := {} ## the area he is in
var turn := 0.0 ## how far the keys are turned from the usual picture, in radians
var _k := 0.0
var _by_hand := false ## he was put here (a lamp, a save), not walked in
var _shown := {} ## the area whose picture is on the screen, also while it fades
var _orb := [] ## the picture as it flies: what it looks at, yaw, pitch, how far away
var _fresh := 9.0 ## seconds since the last change
var _drift := 0.0 ## which way along the line he came in
var _near := 0.5
var _mid := Vector3.INF
var _want := 0.0
var _pressed := Vector2.ZERO
var _from := [] ## the picture a flight from one area to the next began with,
var _fly := 1.0 ## how far that flight has come, 0 to 1,
var _took := 1.0 ## and how many seconds it takes
var _pace := 1.0 ## seconds for the flight from the usual picture into an area, or back
var _dip := -1.0 ## seconds since the picture began to close for a big turn
var dark := false ## it is closed, or opening again: what it does now nobody sees
var _lit := 0.0
var _told := false ## a scene played a moment ago


func setup(level: SliceLevel) -> void:
	lv = level
	list = all_of(lv.plan)


## The areas of a level, with what each leaves out. A stage gets the numbers of its kind.
static func all_of(plan: SlicePlan) -> Array:
	return plan.d.views.map(func(v): return SlicePlan.filled(SlicePlan.filled(v, LOOKS[v.look]) if v.get("look", "") in ["stage", "wall", "behind"] else v, FIRST))


## Does this place lie between a stage and its camera? Nothing tall grows there.
static func before_stage(plan: SlicePlan, x: float, z: float) -> bool:
	for v: Dictionary in plan.d.views:
		if v.get("look", "") == "stage":
			var a := deg_to_rad(float(v.yaw))
			var way := Vector2(sin(a), cos(a))
			var off := Vector2(x - v.at[0], z - v.at[1])
			var deep := off.dot(way)
			if deep < float(v.half[1]) and deep > -26.0 and absf(off.dot(way.orthogonal())) < float(v.half[0]) + 8.0:
				return true
	return false


static func ahead_of(v: Dictionary) -> Vector3:
	var a := deg_to_rad(float(v.yaw))
	return Vector3(sin(a), 0, cos(a))


static func right_of(v: Dictionary) -> Vector3:
	return ahead_of(v).cross(Vector3.UP)


## What "right" and "up" on the screen mean in the land.
func right() -> Vector3:
	return Vector3(-0.70710678, 0, 0.70710678).rotated(Vector3.UP, turn + (lv.gaze.turn if lv.gaze else 0.0))


func ahead() -> Vector3:
	return Vector3(0.70710678, 0, 0.70710678).rotated(Vector3.UP, turn + (lv.gaze.turn if lv.gaze else 0.0))


## "lies": degrees the area itself is turned, when that is not the way its camera looks: a road that runs north, seen
## in the usual direction. Then "half" is across and along that.
static func _lie(v: Dictionary) -> Dictionary:
	return {"yaw": v.lies} if v.has("lies") else v


static func inside(v: Dictionary, p: Vector3, more := 0.0) -> bool:
	var off := Vector3(p.x - v.at[0], 0, p.z - v.at[1])
	return absf(off.dot(right_of(_lie(v)))) < float(v.half[0]) + more and absf(off.dot(ahead_of(_lie(v)))) < float(v.half[1]) + more


## Is he kept on a line just now?
func on_line() -> bool:
	return not now.is_empty() and now.line


## Where the keys send him: on a line only to the left and right, and softly back to it.
func way(stick: Vector2) -> Vector3:
	if not on_line():
		return (right() * stick.x + ahead() * stick.y).limit_length(1.0)
	var off := (lv.hero.position - Vector3(now.at[0], 0, now.at[1])).dot(ahead_of(now))
	var back := clampf(-off * 0.8, -0.8, 0.8) if absf(off) > 0.12 and (stick.length() > 0.1 or absf(off) > 0.5) else 0.0
	var on := stick.x
	if turn != _want: # the key he came in with still leads on, the way it led him here
		on = (right() * stick.x + ahead() * stick.y).dot(right_of(now))
		if stick.length() > 0.1:
			on = (signf(on) if absf(on) > 0.3 else _drift) * stick.length()
	return (right_of(now) * on + ahead_of(now) * back).limit_length(1.0)


const MOST := 3 ## directions, besides the usual one, that the areas of one level may turn the picture to; a further one keeps the usual picture
var _ways: Array = [] ## those already seen (Reddy, 1 Jan: "Should be max 2/3 per level. We don't want to break immersion")


func _pick() -> Dictionary:
	var v := _pick_any()
	if v.is_empty() or turn_between({}, v) <= 20.0 or _ways.any(func(w): return turn_between(w, v) <= 20.0):
		return v
	if _ways.size() >= MOST:
		return {}
	_ways.append(v)
	return v


func _pick_any() -> Dictionary:
	if lv.arena.up() or lv.in_scene():
		return {}
	var p := lv.hero.position
	if not now.is_empty() and not _high_enough(now, p):
		return {}
	if not now.is_empty() and inside(now, p, EDGE if _fresh > SURE else WELL):
		for v in list:
			if v.get("over", false) and not is_same(v, now) and _fresh > SURE and (v.when.is_empty() or lv.story.holds(v.when)) and _within(v, p, DEEP):
				return v
		return now
	for v in list:
		if not v.when.is_empty() and not lv.story.holds(v.when):
			continue
		if not _high_enough(v, p):
			continue
		if v.look == "stage" and not _by_hand and now.is_empty() and float(v.half[0]) - absf((p - Vector3(v.at[0], 0, v.at[1])).dot(right_of(v))) > float(v.ends) + DEEP:
			continue # one comes onto a stage from its left or its right end, never through the picture
		if not now.is_empty(): # out of one and into the one beside it: straight over, not by way of the usual picture
			if inside(v, p, EDGE):
				return v
		elif _within(v, p, DEEP if _fresh > SURE else WELL):
			return v
	return {}


## "between": [low, high]: only while his feet are so high above the plain. On top of a wall he has climbed it lets him go.
func _high_enough(v: Dictionary, p: Vector3) -> bool:
	return not v.has("between") or p.y > float(v.between[0]) and (p.y < float(v.between[1]) or not lv.hero.mover.grounded())


## Is he well inside, or in the middle of an area too narrow for that?
static func _within(v: Dictionary, p: Vector3, by: float) -> bool:
	var off := Vector3(p.x - v.at[0], 0, p.z - v.at[1])
	var a := float(v.half[0])
	var b := float(v.half[1])
	return absf(off.dot(right_of(_lie(v)))) < a - minf(by, a * 0.35) and absf(off.dot(ahead_of(_lie(v)))) < b - minf(by, b * 0.35)


## No free climbing in a camera area, but where it says "climb": true.
func ties() -> bool:
	return not now.is_empty() and not now.climb


## A stage is as deep as one line: he and whoever fights him there stand on it, so that what looks as if it met does meet.
func hold(dt: float) -> void:
	if now.is_empty() or now.look != "stage" or lv.hero.mounted:
		return
	if not inside(now, lv.hero.mover.pos, WELL): # he was set down somewhere else while the picture still closes over the stage: it may not drag him back
		return
	var way := ahead_of(now)
	var mid := Vector3(now.at[0], 0, now.at[1])
	var h := lv.hero
	var off := (h.mover.pos - mid).dot(way)
	var by := off * (1.0 - exp(-dt * 9.0)) if absf(off) > 0.02 else off
	h.mover.pos -= way * by
	h.mover.vel -= way * h.mover.vel.dot(way)
	h.position -= way * by
	for d in lv.demons + lv.allies.bodies():
		if is_instance_valid(d) and not d.dead and inside(now, d.position, 1.0):
			d.position -= way * (d.position - mid).dot(way) * (1.0 - exp(-dt * 6.0))


## The keys change their meaning when he lets go of them or pushes another way, never under his thumb.
func _keys(dt: float) -> void:
	var aim := wrapf(deg_to_rad(float(now.yaw)) - PI / 4.0, -PI, PI) if not now.is_empty() else 0.0
	if aim != _want:
		_want = aim
		_pressed = lv.hero._stick()
	if turn != _want:
		var s := lv.hero._stick()
		if s.length() < 0.2 or _pressed.length() < 0.2 or absf(s.angle_to(_pressed)) > 0.7:
			turn = _want


## Where the camera stands for this area. `on`: where he is; it matters only when the picture follows him.
static func picture(level: SliceLevel, v: Dictionary, on := Vector3.INF) -> Dictionary:
	var a := deg_to_rad(clampf(v.tilt, 0.0, 88.0))
	var shows: float = v.shows if v.shows > 0.0 else maxf(v.half[0], (v.half[1] + ROOM) * sin(a) * 16.0 / 9.0) * 2.0 # all of it, from side to side and from top to bottom
	var far := shows / WIDE
	var mid := level.ground(v.at) if not v.follow or on == Vector3.INF else on
	if v.look == "stage" and on != Vector3.INF: # he moves in a quiet picture; it goes along when he nears its side and stops at the stage's ends
		var floor_ := level.ground(v.at)
		var room := maxf(float(v.half[0]) - shows * 0.5 + 2.0, 0.0)
		var side := right_of(v)
		mid = floor_ + side * clampf((on - floor_).dot(side), -room, room)
		mid.y = floor_.y + clampf(on.y - floor_.y, 0.0, maxf(float(v.tall) - shows * 0.28, 0.0))
	mid.y += v.high
	var way := ahead_of(v)
	if v.follow and v.line and v.look != "stage" and on != Vector3.INF: # it runs along the line with him, and does not sway
		mid -= way * (on - Vector3(v.at[0], 0, v.at[1])).dot(way)
	var eye := mid - way * cos(a) * far + Vector3(0, sin(a) * far, 0)
	var near := maxf(0.5, far - float(v.half[1]) * cos(a) - ROOF * sin(a) - 0.5) if v.cut else 0.5
	if not v.cut: # it may not stand in the earth
		eye.y = maxf(eye.y, level.height_at(eye.x, eye.z) + 1.5)
	return {"eye": Transform3D(Basis(), eye).looking_at(mid, Vector3.UP if a < 1.5 else way), "near": near, "mid": mid}


## Where a picture from the side cuts the land open, one sees earth and not the water under it.
static func earth(level: SliceLevel, v: Dictionary) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	if not v.cut or v.tilt > 30.0:
		return n
	var p := picture(level, v)
	var way := ahead_of(v)
	var eye: Transform3D = p.eye
	var look := -eye.basis.z
	var side := right_of(v)
	var half: float = maxf(v.half[0], v.shows * 0.5) * 1.3 + (4.0 if not v.follow else 20.0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	st.set_normal(-way)
	var mid := Vector3(v.at[0], 0, v.at[1])
	var at := maxf(-half, -300.0)
	while at <= half:
		var q := mid + side * at
		q.y = level.height_at(q.x, q.z)
		for i in 3: # where the cut meets the ground here
			var gap: float = (p.near - (q - eye.origin).dot(look)) / look.dot(way)
			q += way * gap
			q.y = level.height_at(q.x, q.z)
		if v.look == "stage": # a pit seen from the side (a stepwell): the earth ends at its floor, not where the tilted cut happens to leave its near wall
			var inn := mid + side * at - way * (float(v.half[1]) - 0.5)
			var low := level.height_at(inn.x, inn.z)
			if low < q.y - 1.0:
				q.y = low + 0.5
				q += way * ((p.near - (q - eye.origin).dot(look)) / look.dot(way))
		q += way * 0.12
		st.add_vertex(q)
		st.add_vertex(Vector3(q.x, q.y - 30.0, q.z))
		at += 0.5
	n.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_texture = level._tex("mossy_rock/mossy_rock_diff_1k.jpg")
	m.albedo_color = Color(0.36, 0.25, 0.18)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.22
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	m.metallic_specular = 0.0
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	return n


var _earth := {} ## area number -> its cut earth


func _show_earth() -> void:
	for i in list.size():
		var on: bool = _k > 0.8 and is_same(list[i], _shown) and _near > 0.5
		if on and not _earth.has(i):
			_earth[i] = earth(lv, list[i])
			lv.add_child(_earth[i])
		if _earth.has(i):
			_earth[i].visible = on


## A picture as what it looks at, yaw, pitch and distance. Blended so, he never leaves the picture while it flies.
static func _orbit(eye: Transform3D, at: Vector3, yaw := INF) -> Array:
	var way := -eye.basis.z
	var flat := Vector2(way.x, way.z)
	return [at, atan2(way.x, way.z) if flat.length() > 0.2 or yaw == INF else yaw, asin(clampf(-way.y, -1.0, 1.0)), eye.origin.distance_to(at)]


static func _between(a: Array, b: Array, k: float) -> Array:
	return [(a[0] as Vector3).lerp(b[0], k), lerp_angle(a[1], b[1], k), lerpf(a[2], b[2], k), lerpf(a[3], b[3], k)]


## How long a change from one picture to another takes: no quicker than `secs`, and never faster than TURN, TILT and ZOOM.
static func span(a: Array, b: Array, secs: float) -> float:
	var turn := absf(rad_to_deg(angle_difference(a[1], b[1])))
	var tilt := absf(rad_to_deg(b[2] - a[2]))
	var zoom := absf(log(maxf(b[3], 0.5) / maxf(a[3], 0.5)))
	return maxf(maxf(secs, turn / TURN), maxf(tilt / TILT, zoom / ZOOM)) * (1.25 if calm else 1.0)


## Degrees between the directions of two areas; no area: the usual picture.
static func turn_between(a: Dictionary, b: Dictionary) -> float:
	return absf(rad_to_deg(angle_difference(deg_to_rad(float(a.get("yaw", 45.0))), deg_to_rad(float(b.get("yaw", 45.0))))))


static func _stand(o: Array) -> Transform3D:
	var flat := Vector3(sin(o[1]), 0, cos(o[1]))
	var way: Vector3 = flat * cos(o[2]) + Vector3.DOWN * sin(o[2])
	var over: Vector3 = flat * sin(o[2]) + Vector3.UP * cos(o[2])
	return Transform3D(Basis(way.cross(over), over, -way), o[0] - way * o[3])


## Called at the end of the usual camera's work: takes the picture over, or gives it back.
func lean(cam: Camera3D, dt: float) -> void:
	if list.is_empty():
		return
	var real := dt / maxf(Engine.time_scale, 0.1)
	if _told and not lv.in_scene(): # a scene is over: the area he stands in has its picture at once, not by a turn from the usual one
		snap()
	_told = lv.in_scene()
	_fresh += real
	var to := _pick()
	var differs := to.is_empty() != now.is_empty() or not to.is_empty() and not is_same(to, now)
	var cut := false
	_lit -= real
	if _dip >= 0.0: # a big turn happens while the picture is closed
		_dip += real
		if _dip < DIP:
			to = now
			differs = false
		else:
			_dip = -1.0
			_lit = DIP * 2.0
			cut = true
			lv.hud.fade_to(0.0, DIP * 1.6)
	elif differs and calm and _k > 0.0 or differs and calm and not to.is_empty():
		if turn_between(now, to) > BIG and is_instance_valid(lv.hud) and lv.hud.has_method("fade_to"):
			_dip = 0.0
			lv.hud.fade_to(1.0, DIP)
			to = now
			differs = false
	dark = _dip >= 0.0 or _lit > 0.0
	var usual := _orbit(cam.global_transform, cam.global_position - cam.global_basis.z * cam.global_position.distance_to(lv._cam_focus + Vector3.UP))
	if differs:
		_fresh = 0.0
		if to.is_empty() and not _orb.is_empty():
			_pace = span(_orb, usual, float(now.secs))
		if not to.is_empty():
			var along := lv.hero.vel.dot(right_of(to))
			_drift = signf(along) if absf(along) > 0.5 else signf((Vector3(to.at[0], 0, to.at[1]) - lv.hero.position).dot(right_of(to)))
	now = to
	_keys(real)
	if not now.is_empty():
		var fresh := _k <= 0.0
		var new := not is_same(_shown, now)
		if new:
			_shown = now
			_mid = Vector3.INF
		var on := lv.hero.global_position
		if now.follow:
			_mid = on if _mid == Vector3.INF else _mid.lerp(on, clampf(real * 5.0, 0.0, 1.0))
			on = _mid
		var p := picture(lv, now, on)
		var want := _orbit(p.eye, p.mid, deg_to_rad(float(now.yaw)))
		if new and fresh:
			_pace = span(usual, want, float(now.secs))
			_fly = 1.0
		elif new: # from one area straight into the next: one flight, eased at both ends
			_from = _orb
			_fly = 0.0
			_took = span(_from, want, float(now.secs))
		if cut:
			_k = 1.0
			_fly = 1.0
		_fly = move_toward(_fly, 1.0, real / maxf(_took, 0.05))
		_orb = want if fresh or _fly >= 1.0 else _between(_from, want, smoothstep(0.0, 1.0, _fly))
		_near = p.near
	elif cut:
		_k = 0.0
	elif _k <= 0.0:
		return
	_k = move_toward(_k, 0.0 if now.is_empty() else 1.0, real / maxf(_pace, 0.05))
	_show_earth()
	if _k <= 0.0:
		_shown = {}
		air = 1.0
		cam.fov = 40.0
		cam.near = 0.5
		return
	var k := smoothstep(0.0, 1.0, _k)
	air = lerpf(1.0, clampf(USUAL / maxf(_stand(_orb).origin.distance_to(lv.hero.global_position), 1.0), 0.2, 1.0), k)
	cam.global_transform = _stand(_between(usual, _orb, k))
	cam.global_position += lv._kick * k * 0.5
	cam.fov = lerpf(40.0, FOV, k)
	var most := KEEP # on the way out of a court or onto the road he comes to the middle again soon: he must see where he runs
	if now.is_empty():
		most = lerpf(0.15, KEEP, k)
	elif now.follow and _fly < 1.0:
		most = lerpf(KEEP, 0.15, smoothstep(0.0, 1.0, _fly))
	_keep(cam, most)
	cam.near = lerpf(0.5, _near, smoothstep(0.8, 1.0, _k)) # both ways: a cut-away wall must not flash back
	RenderingServer.global_shader_parameter_set("hero_room", 1.9)


## The picture never leaves him behind, whether it flies or an area still holds it: it slides along with him, without turning, so that he stays
## inside its middle part.
func _keep(cam: Camera3D, most := KEEP) -> void:
	var p := cam.global_transform.affine_inverse() * (lv.hero.global_position + Vector3.UP)
	if p.z > -1.0:
		return
	var tall := -p.z * tan(deg_to_rad(cam.fov) * 0.5)
	var wide := tall * 16.0 / 9.0
	cam.global_position += cam.global_basis.x * (p.x - clampf(p.x, -wide * most, wide * most)) + cam.global_basis.y * (p.y - clampf(p.y, -tall * most * 0.8, tall * most))
	cam.global_position.y = maxf(cam.global_position.y, lv.height_at(cam.global_position.x, cam.global_position.z) + 1.5)


## The picture is closed just now (a shot is over): what still flies has arrived when it opens.
func settle() -> void:
	_fresh = 9.0
	_fly = 1.0
	if _pick().is_empty():
		now = {}
	if _k > 0.0:
		_k = 0.001 if now.is_empty() else 1.0


## At once, without a flight: after a fall, or when he is put somewhere.
func snap() -> void:
	now = {}
	_fresh = 9.0
	air = 1.0
	_k = 0.0
	_fly = 1.0
	if _dip >= 0.0: # it was just closing for a turn: nobody else would open it again
		lv.hud.fade_to(0.0, DIP * 1.6)
	_dip = -1.0
	turn = 0.0
	_want = 0.0
	if lv.cam:
		lv.cam.near = 0.5
		lv.cam.fov = 40.0
	if list.is_empty():
		return
	_by_hand = true
	now = _pick()
	_by_hand = false
	if not now.is_empty():
		_k = 0.999
		_shown = now
		_mid = lv.hero.global_position
		var p := picture(lv, now, _mid)
		_orb = _orbit(p.eye, p.mid, deg_to_rad(float(now.yaw)))
		_keys(0.0)
		turn = _want


## What the mouse points at in a picture from the side: on the wall of air he moves along. INF: the usual way will do.
func pointed(o: Vector3, d: Vector3) -> Vector3:
	if now.is_empty() or float(now.tilt) > 25.0 or not now.line:
		return Vector3.INF
	var hit: Variant = Plane(ahead_of(now), lv.hero.global_position).intersects_ray(o, d)
	return hit if hit != null else Vector3.INF
