class_name SliceLitter
extends Object
## What a battle leaves lying about: broken chariots, standards, arrows in the
## ground, small fires. In a level file: "litter": [[kind, x, z, degrees], ...]
## with the kinds of tasks/props.gd, or "fire". Nothing here is solid.


static func build(l: Node3D) -> void:
	for q in l.plan.d.get("litter", []):
		var ring: Dictionary = l.plan.d.get("boss", {})
		if ring.has("at") and q[0] != "arrows" and Vector2(q[1] - ring.at[0], q[2] - ring.at[1]).length() < float(ring.get("ring", 14.0)) + 1.0:
			continue # nothing for him to wade through
		var n: Node3D
		if q[0] == "fire":
			n = SliceProps.make("embers") # it burns on something: broken beams, still glowing
			n.rotation.y = deg_to_rad(q[3])
			var flame := SliceFx.fire(0.6, false)
			flame.position.y = 0.1
			n.add_child(flame)
		else:
			n = SliceProps.make(q[0])
			n.rotation.y = deg_to_rad(q[3])
			for m in n.get_children():
				if m is GeometryInstance3D:
					m.visibility_range_end = 60.0
			if q[0] == "fire_basket": # the street is lit by it
				var glow := OmniLight3D.new()
				glow.light_color = Color(1.0, 0.50, 0.18)
				glow.light_energy = 2.6
				glow.omni_range = 7.5
				glow.omni_attenuation = 1.3
				glow.distance_fade_enabled = true
				glow.distance_fade_begin = 26.0
				glow.distance_fade_length = 8.0
				glow.position.y = 2.1
				n.add_child(glow)
		l.add_child(n)
		n.position = Vector3(q[1], l.height_at(q[1], q[2]), q[2])
		if not "banner" in str(q[0]): # it lies on the slope as the land does; only standards stand upright
			lean(n, l)


## Tilts a thing to the land under it.
static func lean(n: Node3D, l: Node3D, far := 1.0) -> void:
	var p := n.position
	var up := Vector3(l.height_at(p.x - far, p.z) - l.height_at(p.x + far, p.z), 2.0 * far, l.height_at(p.x, p.z - far) - l.height_at(p.x, p.z + far)).normalized()
	var axis := Vector3.UP.cross(up)
	if axis.length() > 0.01:
		n.basis = Basis(axis.normalized(), Vector3.UP.angle_to(up)) * n.basis
