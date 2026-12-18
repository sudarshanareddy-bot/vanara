class_name Terrain
extends Node2D
## The ground of a level. A level's terrain is a list of brush strokes
## ("paint low ground along these points with this radius"). They are painted
## in order onto a grid (one cell = 4 pixels), and a shader draws the grid in
## the bold-outline style, with raised cliff tops shifted up to look 3D.

const CELL := 4
enum { CLIFF, LOW, MUD, WATER, STONE, VINE, HIGH, PATH }
const KIND_NAMES := ["cliff", "low", "mud", "water", "stone", "vine", "high", "path"]
const KIND_LABELS := {"cliff": "Cliff (blocks)", "low": "Grass (low ground)", "mud": "Mud slide",
	"water": "Water", "stone": "Stone floor", "vine": "Vine climb", "high": "High plateau", "path": "Sand path"}

var size := Vector2i(2400, 1800)
var cliff_h := 48.0
var gw := 0
var gh := 0
var grid := PackedByteArray()
var _kinds_img: Image
var _mask_img: Image
var _mat: ShaderMaterial
var _tex_k: ImageTexture
var _tex_m: ImageTexture
var palette := {}


static func kind_id(n: String) -> int:
	var i := KIND_NAMES.find(n)
	return LOW if i < 0 else i


func build(level: Dictionary) -> void:
	var s: Array = level.get("size", [2400, 1800])
	size = Vector2i(int(s[0]), int(s[1]))
	cliff_h = float(level.get("cliff_height", 48))
	gw = int(ceil(size.x / float(CELL)))
	gh = int(ceil(size.y / float(CELL)))
	_kinds_img = Image.create(gw, gh, false, Image.FORMAT_L8)
	_kinds_img.fill(Color8(kind_id(str(level.get("base", "cliff"))) * 20, 0, 0))
	for st in level.get("terrain", []):
		paint_stroke(st)
	refresh()


func paint_stroke(st: Dictionary) -> void:
	var k := kind_id(str(st.get("kind", "low")))
	var r := float(st.get("r", 60))
	var pts: Array = st.get("points", [])
	var col := Color8(k * 20, 0, 0)
	if str(st.get("shape", "")) == "rect" and pts.size() >= 2:
		var a := Vector2(pts[0][0], pts[0][1]) / CELL
		var b := Vector2(pts[1][0], pts[1][1]) / CELL
		var rr := Rect2i(Vector2i(mini(a.x, b.x), mini(a.y, b.y)), Vector2i(absi(int(b.x - a.x)), absi(int(b.y - a.y))))
		rr = rr.intersection(Rect2i(0, 0, gw, gh))
		if rr.size.x > 0 and rr.size.y > 0:
			_kinds_img.fill_rect(rr, col)
		return
	if pts.is_empty():
		return
	var step := maxf(6.0, r * 0.35)
	_disc(Vector2(pts[0][0], pts[0][1]), r, col)
	for i in range(pts.size() - 1):
		var a := Vector2(pts[i][0], pts[i][1])
		var b := Vector2(pts[i + 1][0], pts[i + 1][1])
		var n := maxi(1, int(ceil(a.distance_to(b) / step)))
		for j in range(1, n + 1):
			_disc(a.lerp(b, float(j) / n), r, col)


func _disc(c: Vector2, r: float, col: Color) -> void:
	var cx := c.x / CELL
	var cy := c.y / CELL
	var rc := r / CELL
	var y0 := maxi(0, int(floor(cy - rc)))
	var y1 := mini(gh - 1, int(ceil(cy + rc)))
	for y in range(y0, y1 + 1):
		var dy := (y + 0.5) - cy
		var w2 := rc * rc - dy * dy
		if w2 <= 0.0:
			continue
		var w := sqrt(w2)
		var x0 := maxi(0, int(round(cx - w)))
		var x1 := mini(gw, int(round(cx + w)))
		if x1 > x0:
			_kinds_img.fill_rect(Rect2i(x0, y, x1 - x0, 1), col)


func refresh() -> void:
	## Rebuild the lookup grid and the textures the shader reads.
	var raw := _kinds_img.get_data()
	grid.resize(gw * gh)
	_mask_img = Image.create(gw, gh, false, Image.FORMAT_RGBA8)
	var mask := PackedByteArray()
	mask.resize(gw * gh * 4)
	for i in gw * gh:
		var k := int(round(raw[i] / 20.0))
		grid[i] = k
		var o := i * 4
		mask[o] = 255 if (k == CLIFF or k == HIGH) else 0
		mask[o + 1] = 255 if k == WATER else 0
		mask[o + 2] = 255 if k == MUD else 0
		mask[o + 3] = 255 if k == VINE else 0
	_mask_img.set_data(gw, gh, false, Image.FORMAT_RGBA8, mask)
	if _tex_k == null:
		_tex_k = ImageTexture.create_from_image(_kinds_img)
		_tex_m = ImageTexture.create_from_image(_mask_img)
	else:
		_tex_k.set_image(_kinds_img)
		_tex_m.set_image(_mask_img)
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://scripts/level/terrain.gdshader")
		material = _mat
	_mat.set_shader_parameter("kinds", _tex_k)
	_mat.set_shader_parameter("masks", _tex_m)
	_mat.set_shader_parameter("wsize", Vector2(size))
	_mat.set_shader_parameter("ch", cliff_h)
	for key in palette:
		_mat.set_shader_parameter(key, palette[key])
	queue_redraw()


func set_palette(p: Dictionary) -> void:
	palette = {}
	for k in p:
		palette[k] = Color(str(p[k]))
	if _mat:
		for key in palette:
			_mat.set_shader_parameter(key, palette[key])


func _process(_dt: float) -> void:
	if _mat:
		_mat.set_shader_parameter("tm", Game.clock)


func _draw() -> void:
	# A plain white rectangle the size of the world; the shader colours it.
	draw_rect(Rect2(Vector2.ZERO, Vector2(size)), Color.WHITE)


# ------------------------------------------------------------------ queries
func kind(p: Vector2) -> int:
	var i := int(p.x) / CELL
	var j := int(p.y) / CELL
	if p.x < 0 or p.y < 0 or i >= gw or j >= gh:
		return CLIFF
	return grid[j * gw + i]


func elev(p: Vector2, k: int = -1) -> float:
	if k < 0:
		k = kind(p)
	if k == HIGH or k == CLIFF:
		return cliff_h
	if k == VINE:
		# ramp: higher toward the plateau. Find the nearest HIGH cell above.
		for d in range(0, 260, 8):
			if kind(p + Vector2(0, -d)) == HIGH:
				return cliff_h * clampf(1.0 - d / 140.0, 0.0, 1.0)
		return 0.0
	return 0.0


func walkable_kind(k: int) -> bool:
	return k != CLIFF and k != WATER


func can_step(from: Vector2, to: Vector2) -> bool:
	var a := kind(from)
	var b := kind(to)
	if not walkable_kind(b):
		return false
	# High plateau can only be reached from vines (or from itself)
	if b == HIGH and a != HIGH and a != VINE:
		return false
	if a == HIGH and b != HIGH and b != VINE:
		return false
	return true
