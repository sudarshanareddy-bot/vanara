class_name SliceGreat
extends RefCounted
## Great buildings never vanish: walls, towers and roofs are drawn as far as the eye reaches, in a simpler form the
## smaller they look; only small ornaments go, once they are a speck, and they fade instead of popping.

const TALL := 4.0 ## metres: from this height on it is a building ...
const LONG := 9.0 ## ... or from this length on, if it is at least a man high
const SPECK := 90.0 ## a small thing goes at so many times its own size


## The one place that says how far a piece of a building is seen. `near`: a small thing is drawn at least so far.
static func stand(n: GeometryInstance3D, size: float, near := 60.0) -> void:
	var b := n.get_aabb().size * size
	var wide := maxf(b.x, b.z)
	if b.y >= TALL or (wide >= LONG and b.y >= 1.5):
		n.visibility_range_end = 0.0
		return
	n.visibility_range_end = maxf(near, maxf(b.y, wide) * SPECK)
	n.visibility_range_end_margin = 8.0
	n.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF


## A mesh made in code has only its finest form; this gives it simpler ones, which the engine takes by itself far away.
static func lighter(m: ArrayMesh) -> ArrayMesh:
	if m.get_surface_count() == 0 or m.surface_get_array_len(0) < 3000:
		return m
	var out := ImporterMesh.new()
	for i in m.get_surface_count():
		var st := SurfaceTool.new()
		st.create_from(m, i)
		st.index()
		out.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays(), [], {}, m.surface_get_material(i))
	out.generate_lods(60.0, 25.0, [])
	return out.get_mesh()
