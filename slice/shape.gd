class_name SliceShape
extends RefCounted
## Ground shaped by hand in the level builder ("shape" in a level's file): each entry is one stroke of the
## mouse, {"do": raise | cliff | lower | flat | gorge | river, "wide", "high", "way": [[x, z], ...]}.
## They are laid on the land in the order they were drawn, so a later one changes an earlier one.

const KINDS := {
	"raise": {"says": "Raised ground", "wide": 9.0, "high": 3.0},
	"cliff": {"says": "Cliff", "wide": 7.0, "high": 6.0},
	"lower": {"says": "Lowered ground", "wide": 9.0, "high": 2.5},
	"flat": {"says": "Flat ground", "wide": 8.0, "high": 0.0},
	"gorge": {"says": "Gorge", "wide": 4.5, "high": 7.0},
	"river": {"says": "River", "wide": 4.0, "high": 1.8},
}
const BANK := 3.0 ## metres a river's bank slopes


static func lay(w: SliceWorld) -> void:
	for s: Dictionary in w.plan.d.shape:
		if KINDS.has(s.get("do", "")) and not s.get("way", []).is_empty():
			_stroke(w, s)


## Metres from a point to the line that was drawn.
static func gap(way: Array, p: Vector2) -> float:
	var best := Vector2(way[0][0], way[0][1]).distance_to(p)
	for i in range(1, way.size()):
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(way[i - 1][0], way[i - 1][1]), Vector2(way[i][0], way[i][1]))))
	return best


static func _stroke(w: SliceWorld, s: Dictionary) -> void:
	var way: Array = s.way
	var wide: float = maxf(s.wide, 1.0)
	var high: float = s.high
	var reach := wide + BANK + 2.0
	var a := Vector2(INF, INF)
	var b := -a
	for q in way:
		a = a.min(Vector2(q[0], q[1]))
		b = b.max(Vector2(q[0], q[1]))
	var even := w.height(way[0][0], way[0][1]) # what "flat" makes level with: the place where the stroke began
	var bed := SliceWorld.WATER - high
	for j in range(maxi(floori(a.y - reach) - w.z0, 0), mini(ceili(b.y + reach) - w.z0, w.deep) + 1):
		for i in range(maxi(floori(a.x - reach) - w.x0, 0), mini(ceili(b.x + reach) - w.x0, w.wide) + 1):
			var p := Vector2(w.x0 + i, w.z0 + j)
			var d := gap(way, p)
			if d > reach:
				continue
			var k := j * (w.wide + 1) + i
			var y := w.heights[k]
			var rough := w._edge.get_noise_2d(p.x, p.y) # rock breaks unevenly
			match s.do:
				"raise": y += high * (1.0 - smoothstep(0.0, wide, d))
				"lower": y -= high * (1.0 - smoothstep(0.0, wide, d))
				"flat": y = lerpf(even, y, smoothstep(wide * 0.75, wide + 1.5, d))
				"cliff": y += high * (1.0 - smoothstep(wide - 1.2, wide + 0.3, d + rough * 1.6))
				"gorge": y -= high * (1.0 - smoothstep(wide - 1.2, wide + 0.3, d + rough * 1.6))
				"river": y = minf(y, lerpf(bed, y, smoothstep(wide, wide + BANK, d + rough)))
			w.heights[k] = y
